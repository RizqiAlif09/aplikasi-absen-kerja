import { Column, Entity, PrimaryGeneratedColumn } from 'typeorm';
import { timestampColumnType } from './column-types';
@Entity('audit_logs')
export class AuditLog {
  @PrimaryGeneratedColumn('uuid') id: string;
  @Column({ type: 'varchar', nullable: true }) actorId: string | undefined;
  @Column() action: string;
  @Column() entity: string;
  @Column({ type: 'varchar', nullable: true }) entityId: string | undefined;
  @Column({ type: 'text', nullable: true }) details: string | undefined;
  @Column({ type: timestampColumnType, default: () => 'CURRENT_TIMESTAMP' }) createdAt: Date;
}
