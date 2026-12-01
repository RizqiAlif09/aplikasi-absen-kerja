import { BadRequestException, Controller, Get, Patch, Param, Post, Put, Query, Body, UseGuards } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository, Between } from 'typeorm';
import * as bcrypt from 'bcrypt';
import { JwtAuthGuard } from '../auth/jwt.guard';
import { Roles, CurrentUser } from '../common/decorators';
import { RolesGuard } from '../auth/roles.guard';
import { Employee } from '../entities/employee.entity';
import { Location } from '../entities/location.entity';
import { WorkSchedule } from '../entities/work-schedule.entity';
import { Attendance } from '../entities/attendance.entity';
import { Correction } from '../entities/correction.entity';
import { AuditLog } from '../entities/audit-log.entity';
import { EmployeeDto, LocationDto, ScheduleDto, ReviewDto } from './dto';
import { Response } from 'express';
import { Res } from '@nestjs/common';
import { workDateJakarta } from '../common/time';

@Controller('admin')
@UseGuards(JwtAuthGuard, RolesGuard)
@Roles('admin')
export class AdminController {
  constructor(
    @InjectRepository(Employee) private employeeRepo: Repository<Employee>,
    @InjectRepository(Location) private locationRepo: Repository<Location>,
    @InjectRepository(WorkSchedule) private schedules: Repository<WorkSchedule>,
    @InjectRepository(Attendance) private attendances: Repository<Attendance>,
    @InjectRepository(Correction) private corrections: Repository<Correction>,
    @InjectRepository(AuditLog) private audits: Repository<AuditLog>,
  ) {}

  private async audit(actorId: string, action: string, entity: string, entityId: string, details?: object) {
    await this.audits.save(this.audits.create({ actorId, action, entity, entityId, details: details ? JSON.stringify(details) : undefined }));
  }

  @Get('dashboard')
  async dashboard() {
    const today = workDateJakarta();
    const employees = await this.employeeRepo.count();
    const attendances = await this.attendances.find({ where: { workDate: today } });
    return { date: today, employeeCount: employees, presentCount: attendances.filter((x) => x.checkInAt).length, lateCount: attendances.filter((x) => x.inStatus === 'late').length, pendingCorrections: await this.corrections.countBy({ status: 'pending' }) };
  }

  @Get('employees') listEmployees() { return this.employeeRepo.find({ order: { employeeCode: 'ASC' } }); }
  @Post('employees') async createEmployee(@Body() dto: EmployeeDto, @CurrentUser() user: any) {
    const row = await this.employeeRepo.save(this.employeeRepo.create({ employeeCode: dto.employeeCode, name: dto.name, role: dto.role, jobTitle: dto.jobTitle, locationId: dto.locationId, pinHash: await bcrypt.hash(dto.pin, 12), isActive: true }));
    await this.audit(user.id, 'employee.create', 'employee', row.id);
    return { id: row.id, employeeCode: row.employeeCode, name: row.name, role: row.role, jobTitle: row.jobTitle, locationId: row.locationId };
  }

  @Get('locations') listLocations() { return this.locationRepo.find({ order: { name: 'ASC' } }); }
  @Post('locations') async createLocation(@Body() dto: LocationDto, @CurrentUser() user: any) {
    const row = await this.locationRepo.save(this.locationRepo.create(dto));
    await this.audit(user.id, 'location.create', 'location', row.id);
    return row;
  }

  @Get('schedule') schedule() { return this.schedules.find(); }
  @Put('schedule') async putSchedule(@Body() dto: ScheduleDto, @CurrentUser() user: any) {
    let row = dto.locationId ? await this.schedules.findOneBy({ locationId: dto.locationId }) : await this.schedules.findOne({ where: {} });
    row = await this.schedules.save(row ? this.schedules.merge(row, dto) : this.schedules.create(dto));
    await this.audit(user.id, 'schedule.update', 'work_schedule', row.id);
    return row;
  }

  @Get('corrections') correctionList(@Query('status') status: string) {
    return this.corrections.find({ where: status ? { status: status as any } : {}, order: { createdAt: 'DESC' } });
  }
  @Patch('corrections/:id') async review(@Param('id') id: string, @Body() dto: ReviewDto, @CurrentUser() user: any) {
    const row = await this.corrections.findOneBy({ id });
    if (!row) throw new BadRequestException('Correction not found');
    row.status = dto.status; row.reviewNote = dto.reviewNote; row.reviewedBy = user.id; row.reviewedAt = new Date();
    await this.corrections.save(row);
    await this.audit(user.id, 'correction.review', 'correction_request', id, { status: dto.status });
    return row;
  }

  @Get('reports') async reports(@Query('from') from: string, @Query('to') to: string) {
    if (!from || !to) throw new BadRequestException('from and to are required (YYYY-MM-DD)');
    const items = await this.attendances.createQueryBuilder('a').leftJoinAndSelect('a.employee', 'employee')
      .where('a.workDate >= :from AND a.workDate <= :to', { from, to }).orderBy('a.workDate', 'DESC').getMany();
    return { items };
  }

  @Get('reports/export') async exportCsv(@Query('from') from: string, @Query('to') to: string, @Res() res: Response) {
    if (!from || !to) throw new BadRequestException('from and to are required (YYYY-MM-DD)');
    const items = await this.attendances.find({ where: { workDate: Between(from, to) }, order: { workDate: 'DESC' } });
    const lines = [['workDate','employeeId','checkInAt','checkOutAt','lateMinutes','overtimeMinutes'].join(','), ...items.map((x) => [x.workDate,x.employeeId,x.checkInAt?.toISOString() || '',x.checkOutAt?.toISOString() || '',x.lateMinutes,x.overtimeMinutes].join(','))];
    res.setHeader('Content-Type','text/csv; charset=utf-8');
    res.setHeader('Content-Disposition','attachment; filename="attendance-report.csv"');
    res.send(lines.join('\n'));
  }
}
