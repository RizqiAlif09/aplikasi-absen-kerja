import { Column, Entity, PrimaryGeneratedColumn } from 'typeorm';
@Entity('locations')
export class Location {
  @PrimaryGeneratedColumn('uuid') id: string;
  @Column() name: string;
  @Column({ type: 'varchar', nullable: true }) address: string | undefined;
  @Column('double precision') latitude: number;
  @Column('double precision') longitude: number;
  @Column('integer') radiusM: number;
  @Column({ default: true }) isActive: boolean;
}
