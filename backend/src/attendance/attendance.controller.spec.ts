import { Test } from '@nestjs/testing';
import { getRepositoryToken } from '@nestjs/typeorm';
import { Attendance } from '../entities/attendance.entity';
import { AttendanceEvent } from '../entities/attendance-event.entity';
import { Employee } from '../entities/employee.entity';
import { Location } from '../entities/location.entity';
import { WorkSchedule } from '../entities/work-schedule.entity';
import { Correction } from '../entities/correction.entity';
import { AuditLog } from '../entities/audit-log.entity';
import { AttendanceController } from './attendance.controller';

describe('AttendanceController idempotency', () => {
  it('scopes existing event lookup to the authenticated employee', async () => {
    const attendances = {
      findOne: jest.fn().mockResolvedValue(null),
    };
    const events = {
      findOne: jest.fn().mockResolvedValue(null),
      create: jest.fn((row: Record<string, unknown>) => row),
      save: jest.fn(async (row: Record<string, unknown>) => ({
        ...row,
        id: 'event-for-worker-2',
      })),
    };
    const employees = {
      findOneByOrFail: jest.fn().mockResolvedValue({
        id: 'worker-2',
        locationId: undefined,
      }),
    };
    const locations = { findOneBy: jest.fn() };
    const schedules = { findOne: jest.fn().mockResolvedValue(null) };
    const corrections = {};
    const audits = {
      create: jest.fn((row: Record<string, unknown>) => row),
      save: jest.fn(async (row: Record<string, unknown>) => row),
    };

    const module = await Test.createTestingModule({
      controllers: [AttendanceController],
      providers: [
        { provide: getRepositoryToken(Attendance), useValue: attendances },
        { provide: getRepositoryToken(AttendanceEvent), useValue: events },
        { provide: getRepositoryToken(Employee), useValue: employees },
        { provide: getRepositoryToken(Location), useValue: locations },
        { provide: getRepositoryToken(WorkSchedule), useValue: schedules },
        { provide: getRepositoryToken(Correction), useValue: corrections },
        { provide: getRepositoryToken(AuditLog), useValue: audits },
      ],
    }).compile();
    const controller = module.get(AttendanceController);

    const response = await controller.event(
      { id: 'worker-2' },
      {
        type: 'check_in',
        latitude: 0,
        longitude: 0,
        accuracyM: 20,
        isMocked: true,
        livenessPassed: true,
        idempotencyKey: 'key-known-to-another-user',
      },
    );

    expect(events.findOne).toHaveBeenCalledWith({
      where: {
        employeeId: 'worker-2',
        idempotencyKey: 'key-known-to-another-user',
      },
    });
    expect(response.event.employeeId).toBe('worker-2');
  });
});
