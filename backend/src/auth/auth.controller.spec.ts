import { BadRequestException, UnauthorizedException } from '@nestjs/common';
import { Test } from '@nestjs/testing';
import { getRepositoryToken } from '@nestjs/typeorm';
import * as bcrypt from 'bcrypt';
import { JwtService } from '@nestjs/jwt';
import { Employee } from '../entities/employee.entity';
import { AuthController } from './auth.controller';

describe('AuthController change PIN', () => {
  type PinRecord = Pick<Employee, 'id' | 'pinHash' | 'isActive'>;
  const savedEmployees: PinRecord[] = [];
  const employees = {
    findOneBy: jest.fn(),
    save: jest.fn(async (value: PinRecord) => {
      savedEmployees.push(value);
      return value;
    }),
  };
  let controller: AuthController;
  let employee: PinRecord;

  beforeEach(async () => {
    const pinHash = await bcrypt.hash('1234', 4);
    employee = {
      id: 'worker-1',
      pinHash,
      isActive: true,
    };
    employees.findOneBy.mockReset().mockResolvedValue(employee);
    employees.save.mockClear();
    savedEmployees.length = 0;

    const module = await Test.createTestingModule({
      controllers: [AuthController],
      providers: [
        { provide: getRepositoryToken(Employee), useValue: employees },
        { provide: JwtService, useValue: { signAsync: jest.fn() } },
      ],
    }).compile();
    controller = module.get(AuthController);
  });

  it('stores a hash of the new PIN after verifying the current PIN', async () => {
    await expect(
      controller.changePin(
        { id: 'worker-1' },
        { currentPin: '1234', newPin: '5678' },
      ),
    ).resolves.toEqual({ message: 'PIN berhasil diubah.' });

    expect(employees.save).toHaveBeenCalledTimes(1);
    const savedEmployee = savedEmployees[0];
    expect(savedEmployee.pinHash).not.toBe('5678');
    await expect(bcrypt.compare('5678', savedEmployee.pinHash)).resolves.toBe(
      true,
    );
  });

  it('rejects an incorrect current PIN without saving', async () => {
    await expect(
      controller.changePin(
        { id: 'worker-1' },
        { currentPin: '9999', newPin: '5678' },
      ),
    ).rejects.toBeInstanceOf(UnauthorizedException);
    expect(employees.save).not.toHaveBeenCalled();
  });

  it('rejects reusing the current PIN', async () => {
    await expect(
      controller.changePin(
        { id: 'worker-1' },
        { currentPin: '1234', newPin: '1234' },
      ),
    ).rejects.toBeInstanceOf(BadRequestException);
    expect(employees.save).not.toHaveBeenCalled();
  });

  it('rejects inactive employees', async () => {
    employees.findOneBy.mockResolvedValue({ ...employee, isActive: false });

    await expect(
      controller.changePin(
        { id: 'worker-1' },
        { currentPin: '1234', newPin: '5678' },
      ),
    ).rejects.toBeInstanceOf(UnauthorizedException);
    expect(employees.save).not.toHaveBeenCalled();
  });
});
