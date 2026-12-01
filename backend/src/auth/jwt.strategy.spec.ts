import { UnauthorizedException } from '@nestjs/common';
import { Test } from '@nestjs/testing';
import { getRepositoryToken } from '@nestjs/typeorm';
import { Employee } from '../entities/employee.entity';
import { JwtStrategy } from './jwt.strategy';

describe('JwtStrategy', () => {
  const findOneBy = jest.fn();
  let strategy: JwtStrategy;

  beforeEach(async () => {
    findOneBy.mockReset();
    const module = await Test.createTestingModule({
      providers: [
        JwtStrategy,
        { provide: getRepositoryToken(Employee), useValue: { findOneBy } },
      ],
    }).compile();
    strategy = module.get(JwtStrategy);
  });

  it('rejects missing and inactive employees', async () => {
    findOneBy.mockResolvedValueOnce(null);
    await expect(strategy.validate({ sub: 'missing' })).rejects.toBeInstanceOf(
      UnauthorizedException,
    );

    findOneBy.mockResolvedValueOnce({ id: 'inactive', isActive: false });
    await expect(strategy.validate({ sub: 'inactive' })).rejects.toBeInstanceOf(
      UnauthorizedException,
    );
  });

  it('uses the active employee role from the database', async () => {
    findOneBy.mockResolvedValue({
      id: 'employee-1',
      employeeCode: 'EMP-001',
      role: 'worker',
      isActive: true,
    });

    await expect(
      strategy.validate({ sub: 'employee-1' }),
    ).resolves.toEqual({
      id: 'employee-1',
      employeeCode: 'EMP-001',
      role: 'worker',
    });
  });
});
