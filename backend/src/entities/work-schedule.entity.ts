import { Column, Entity, PrimaryGeneratedColumn } from 'typeorm';
@Entity('work_schedules')
export class WorkSchedule {
  @PrimaryGeneratedColumn('uuid') id: string;
  @Column({ nullable: true }) locationId: string;
  @Column({ default: '07:00' }) checkInOpen: string;
  @Column({ default: '08:00' }) checkInLateAfter: string;
  @Column({ default: '12:00' }) checkInCutoff: string;
  @Column({ default: '16:00' }) checkoutOpen: string;
  @Column({ default: '17:00' }) overtimeAfter: string;
}
