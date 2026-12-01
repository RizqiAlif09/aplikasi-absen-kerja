import { BadRequestException, Controller, Get, Post, Query, UseGuards, Body } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { Attendance } from '../entities/attendance.entity';
import { AttendanceEvent } from '../entities/attendance-event.entity';
import { Employee } from '../entities/employee.entity';
import { Location } from '../entities/location.entity';
import { WorkSchedule } from '../entities/work-schedule.entity';
import { Correction } from '../entities/correction.entity';
import { AuditLog } from '../entities/audit-log.entity';
import { JwtAuthGuard } from '../auth/jwt.guard';
import { CurrentUser } from '../common/decorators';
import { EventDto, CorrectionDto } from './dto';
import { haversineMeters, minutesInJakarta, workDateJakarta } from '../common/time';

@Controller('attendance')
@UseGuards(JwtAuthGuard)
export class AttendanceController {
  constructor(
    @InjectRepository(Attendance) private attendances: Repository<Attendance>,
    @InjectRepository(AttendanceEvent) private events: Repository<AttendanceEvent>,
    @InjectRepository(Employee) private employees: Repository<Employee>,
    @InjectRepository(Location) private locations: Repository<Location>,
    @InjectRepository(WorkSchedule) private schedules: Repository<WorkSchedule>,
    @InjectRepository(Correction) private correctionRepo: Repository<Correction>,
    @InjectRepository(AuditLog) private audits: Repository<AuditLog>,
  ) {}

  private async context(employeeId: string) {
    const employee = await this.employees.findOneByOrFail({ id: employeeId });
    const location = employee.locationId ? await this.locations.findOneBy({ id: employee.locationId }) : null;
    const schedule = location ? await this.schedules.findOne({ where: { locationId: location.id } }) : await this.schedules.findOne({ where: {} });
    return { employee, location, schedule: schedule || null };
  }

  @Get('today')
  async today(@CurrentUser() user: any) {
    const { employee, location } = await this.context(user.id);
    const now = new Date();
    const workDate = workDateJakarta(now);
    const attendance = await this.attendances.findOne({ where: { employeeId: employee.id, workDate } });
    const distanceM = null;
    return {
      workDate, serverTime: now.toISOString(),
      attendance: attendance ? {
        checkInAt: attendance.checkInAt, checkOutAt: attendance.checkOutAt, inStatus: attendance.inStatus,
        outStatus: attendance.outStatus, lateMinutes: attendance.lateMinutes, overtimeMinutes: attendance.overtimeMinutes,
      } : null,
      location: location ? { name: location.name, radiusM: location.radiusM, latitude: location.latitude, longitude: location.longitude } : null,
      distanceM, accuracyM: null, canCheckIn: !attendance?.checkInAt, canCheckOut: !!attendance?.checkInAt && !attendance?.checkOutAt,
    };
  }

  @Get('history')
  async history(@CurrentUser() user: any, @Query('month') month: string) {
    if (!/^\d{4}-\d{2}$/.test(month || '')) throw new BadRequestException('month must be YYYY-MM');
    const items = await this.attendances.find({ where: { employeeId: user.id }, order: { workDate: 'DESC' } });
    return { items: items.filter((x) => x.workDate.startsWith(month)) };
  }

  @Get('overtime')
  async overtime(@CurrentUser() user: any, @Query('month') month: string) {
    if (!/^\d{4}-\d{2}$/.test(month || '')) throw new BadRequestException('month must be YYYY-MM');
    const items = await this.attendances.find({ where: { employeeId: user.id } });
    const filtered = items.filter((x) => x.workDate.startsWith(month) && x.overtimeMinutes > 0);
    return { totalMinutes: filtered.reduce((sum, x) => sum + x.overtimeMinutes, 0), items: filtered };
  }

  @Post('events')
  async event(@CurrentUser() user: any, @Body() dto: EventDto) {
    const existing = await this.events.findOne({
      where: { employeeId: user.id, idempotencyKey: dto.idempotencyKey },
    });
    if (existing) return { attendance: existing.attendanceId ? await this.attendances.findOneBy({ id: existing.attendanceId }) : null, event: existing, serverTime: existing.serverTime.toISOString(), status: existing.result, lateMinutes: 0, overtimeMinutes: 0, distanceM: existing.distanceM, verificationMode: 'mock' };

    const now = new Date();
    const workDate = workDateJakarta(now);
    const seconds = minutesInJakarta(now);
    const { location, schedule } = await this.context(user.id);
    const distanceM = location ? haversineMeters(dto.latitude, dto.longitude, location.latitude, location.longitude) : null;
    let result = 'accepted';
    if (dto.accuracyM > 50) result = 'rejected_accuracy';
    else if (dto.isMocked) result = 'rejected_mock_location';
    else if (!dto.livenessPassed) result = 'rejected_liveness';
    else if (!location || distanceM === null || distanceM > location.radiusM) result = 'rejected_outside_radius';
    else if (dto.type === 'check_in' && (seconds < 7 * 3600 || seconds > 12 * 3600)) result = 'rejected_time_window';
    else if (dto.type === 'check_out' && seconds < 16 * 3600) result = 'rejected_time_window';

    let attendance = await this.attendances.findOne({ where: { employeeId: user.id, workDate } });
    if (result === 'accepted') {
      if (!attendance) attendance = this.attendances.create({ employeeId: user.id, workDate, lateMinutes: 0, overtimeMinutes: 0 });
      if (dto.type === 'check_in') {
        if (attendance.checkInAt) result = 'rejected_duplicate';
        else {
          attendance.checkInAt = now;
          attendance.lateMinutes = seconds > 8 * 3600 ? Math.floor((seconds - 8 * 3600) / 60) : 0;
          attendance.inStatus = attendance.lateMinutes > 0 ? 'late' : 'on_time';
        }
      } else {
        if (!attendance.checkInAt) result = 'rejected_no_checkin';
        else if (attendance.checkOutAt) result = 'rejected_duplicate';
        else {
          attendance.checkOutAt = now;
          attendance.overtimeMinutes = seconds > 17 * 3600 ? Math.floor((seconds - 17 * 3600) / 60) : 0;
          attendance.outStatus = attendance.overtimeMinutes > 0 ? 'overtime' : 'normal';
        }
      }
      if (['accepted'].includes(result)) attendance = await this.attendances.save(attendance);
      else attendance = await this.attendances.save(attendance);
    }
    const event = await this.events.save(this.events.create({
      attendanceId: attendance?.id, employeeId: user.id, eventType: dto.type, serverTime: now,
      latitude: dto.latitude, longitude: dto.longitude, accuracyM: dto.accuracyM,
      distanceM: distanceM ?? undefined, isMocked: dto.isMocked, livenessPassed: dto.livenessPassed,
      result, idempotencyKey: dto.idempotencyKey, verificationMode: 'mock',
    }));
    await this.audits.save(this.audits.create({ actorId: user.id, action: 'attendance.event', entity: 'attendance_event', entityId: event.id, details: JSON.stringify({ result, workDate }) }));
    return { attendance, event, serverTime: now.toISOString(), status: result, lateMinutes: attendance?.lateMinutes || 0, overtimeMinutes: attendance?.overtimeMinutes || 0, distanceM, verificationMode: 'mock' };
  }

  @Post('corrections')
  async submitCorrection(@CurrentUser() user: any, @Body() dto: CorrectionDto) {
    const attendance = await this.attendances.findOneBy({ id: dto.attendanceId, employeeId: user.id });
    if (!attendance) throw new BadRequestException('Attendance not found');
    const row = await this.correctionRepo.save(this.correctionRepo.create({ attendanceId: dto.attendanceId, employeeId: user.id, reason: dto.reason, attachmentName: dto.attachmentName }));
    await this.audits.save(this.audits.create({ actorId: user.id, action: 'correction.submit', entity: 'correction_request', entityId: row.id }));
    return row;
  }

  @Get('corrections')
  async listCorrections(@CurrentUser() user: any) {
    const items = await this.correctionRepo.find({ where: { employeeId: user.id }, order: { createdAt: 'DESC' } });
    return { items };
  }
}
