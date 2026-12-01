import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { AdminController } from './admin.controller';
import { Employee } from '../entities/employee.entity';
import { Location } from '../entities/location.entity';
import { WorkSchedule } from '../entities/work-schedule.entity';
import { Attendance } from '../entities/attendance.entity';
import { Correction } from '../entities/correction.entity';
import { AuditLog } from '../entities/audit-log.entity';
import { AuthModule } from '../auth/auth.module';

@Module({
  imports: [TypeOrmModule.forFeature([Employee, Location, WorkSchedule, Attendance, Correction, AuditLog]), AuthModule],
  controllers: [AdminController],
})
export class AdminModule {}
