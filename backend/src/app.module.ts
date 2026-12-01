import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { JwtModule } from '@nestjs/jwt';
import { PassportModule } from '@nestjs/passport';
import { ThrottlerModule } from '@nestjs/throttler';
import * as path from 'path';
import { Employee } from './entities/employee.entity';
import { Location } from './entities/location.entity';
import { WorkSchedule } from './entities/work-schedule.entity';
import { Attendance } from './entities/attendance.entity';
import { AttendanceEvent } from './entities/attendance-event.entity';
import { Correction } from './entities/correction.entity';
import { AuditLog } from './entities/audit-log.entity';
import { AuthModule } from './auth/auth.module';
import { AttendanceModule } from './attendance/attendance.module';
import { AdminModule } from './admin/admin.module';

const databaseModule = process.env.DATABASE_URL
  ? TypeOrmModule.forRoot({
      type: 'postgres',
      url: process.env.DATABASE_URL,
      entities: [Employee, Location, WorkSchedule, Attendance, AttendanceEvent, Correction, AuditLog],
      synchronize: process.env.NODE_ENV !== 'production',
      migrations: [path.join(__dirname, 'migrations', '*.{ts,js}')],
      migrationsRun: false,
    })
  : TypeOrmModule.forRoot({
      type: 'better-sqlite3',
      database: process.env.SQLITE_PATH || path.join(process.cwd(), 'data', 'attendance.sqlite'),
      entities: [Employee, Location, WorkSchedule, Attendance, AttendanceEvent, Correction, AuditLog],
      synchronize: process.env.NODE_ENV !== 'production',
      migrations: [path.join(__dirname, 'migrations', '*.{ts,js}')],
      migrationsRun: false,
    });

@Module({
  imports: [
    databaseModule,
    PassportModule,
    JwtModule.register({}),
    ThrottlerModule.forRoot([{ ttl: Number(process.env.THROTTLE_TTL || 60000), limit: Number(process.env.THROTTLE_LIMIT || 5) }]),
    AuthModule,
    AttendanceModule,
    AdminModule,
  ],
})
export class AppModule {}
