import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { AttendanceController } from './attendance.controller';
import { Attendance } from '../entities/attendance.entity';
import { AttendanceEvent } from '../entities/attendance-event.entity';
import { Employee } from '../entities/employee.entity';
import { Location } from '../entities/location.entity';
import { WorkSchedule } from '../entities/work-schedule.entity';
import { Correction } from '../entities/correction.entity';
import { AuditLog } from '../entities/audit-log.entity';
import { AuthModule } from '../auth/auth.module';

@Module({
  imports: [TypeOrmModule.forFeature([Attendance, AttendanceEvent, Employee, Location, WorkSchedule, Correction, AuditLog]), AuthModule],
  controllers: [AttendanceController],
})
export class AttendanceModule {}
