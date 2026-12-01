import { Column, Entity, PrimaryGeneratedColumn, Unique } from 'typeorm';
import { timestampColumnType } from './column-types';

@Entity('attendance_events')
@Unique(['employeeId', 'idempotencyKey'])
export class AttendanceEvent {
  @PrimaryGeneratedColumn('uuid') id: string;
  @Column({ type: 'varchar', nullable: true }) attendanceId: string | undefined;
  @Column() employeeId: string;
  @Column() eventType: 'check_in' | 'check_out';
  @Column({ type: timestampColumnType }) serverTime: Date;
  @Column({ type: 'double precision' }) latitude: number;
  @Column({ type: 'double precision' }) longitude: number;
  @Column({ type: 'double precision' }) accuracyM: number;
  @Column({ type: 'double precision', nullable: true }) distanceM: number;
  @Column({ default: false }) isMocked: boolean;
  @Column({ default: false }) livenessPassed: boolean;
  @Column() result: string;
  @Column() idempotencyKey: string;
  @Column({ default: 'mock' }) verificationMode: string;
}
