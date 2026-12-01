import { Column, Entity, Index, OneToMany, PrimaryGeneratedColumn } from 'typeorm';
import { Attendance } from './attendance.entity';
import { Correction } from './correction.entity';

@Entity('employees')
export class Employee {
  @PrimaryGeneratedColumn('uuid') id: string;
  @Index({ unique: true }) @Column({ unique: true }) employeeCode: string;
  @Column() name: string;
  @Column() pinHash: string;
  @Column({ default: 'worker' }) role: 'worker' | 'admin';
  @Column({ type: 'varchar', nullable: true }) jobTitle: string | undefined;
  @Column({ type: 'varchar', nullable: true }) locationId: string | undefined;
  @Column({ default: true }) isActive: boolean;
  @OneToMany(() => Attendance, (attendance) => attendance.employee) attendances: Attendance[];
  @OneToMany(() => Correction, (correction) => correction.employee) corrections: Correction[];
}
