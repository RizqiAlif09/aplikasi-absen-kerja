import { Column, Entity, Index, ManyToOne, OneToMany, PrimaryGeneratedColumn, Unique } from 'typeorm';
import { Employee } from './employee.entity';
import { Correction } from './correction.entity';
import { timestampColumnType } from './column-types';
@Entity('attendances')
@Unique(['employeeId', 'workDate'])
@Index(['workDate'])
export class Attendance {
  @PrimaryGeneratedColumn('uuid') id: string;
  @Column() employeeId: string;
  @ManyToOne(() => Employee, (employee) => employee.attendances) employee: Employee;
  @Column('date') workDate: string;
  @Column({ type: timestampColumnType, nullable: true }) checkInAt: Date | undefined;
  @Column({ type: 'varchar', nullable: true }) inStatus: 'on_time' | 'late';
  @Column({ type: 'integer', default: 0 }) lateMinutes: number;
  @Column({ type: timestampColumnType, nullable: true }) checkOutAt: Date | undefined;
  @Column({ type: 'varchar', nullable: true }) outStatus: 'normal' | 'overtime';
  @Column({ type: 'integer', default: 0 }) overtimeMinutes: number;
  @OneToMany(() => Correction, (correction) => correction.attendance) corrections: Correction[];
}
