import { Column, Entity, ManyToOne, PrimaryGeneratedColumn } from 'typeorm';
import { Employee } from './employee.entity';
import { Attendance } from './attendance.entity';
import { timestampColumnType } from './column-types';
@Entity('correction_requests')
export class Correction {
  @PrimaryGeneratedColumn('uuid') id: string;
  @Column() attendanceId: string;
  @ManyToOne(() => Attendance, (attendance) => attendance.corrections) attendance: Attendance;
  @Column() employeeId: string;
  @ManyToOne(() => Employee, (employee) => employee.corrections) employee: Employee;
  @Column() reason: string;
  @Column({ type: 'varchar', nullable: true }) attachmentName: string | undefined;
  @Column({ default: 'pending' }) status: 'pending' | 'approved' | 'rejected';
  @Column({ type: 'varchar', nullable: true }) reviewNote: string | undefined;
  @Column({ nullable: true }) reviewedBy: string;
  @Column({ type: timestampColumnType, nullable: true }) reviewedAt: Date;
  @Column({ type: timestampColumnType, default: () => 'CURRENT_TIMESTAMP' }) createdAt: Date;
}
