import { Injectable, UnauthorizedException } from '@nestjs/common';
import { PassportStrategy } from '@nestjs/passport';
import { ExtractJwt, Strategy } from 'passport-jwt';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { Employee } from '../entities/employee.entity';

@Injectable()
export class JwtStrategy extends PassportStrategy(Strategy) {
  constructor(@InjectRepository(Employee) private readonly employees: Repository<Employee>) {
    super({
      jwtFromRequest: ExtractJwt.fromAuthHeaderAsBearerToken(),
      ignoreExpiration: false,
      secretOrKey: process.env.JWT_SECRET || (process.env.NODE_ENV === 'production' ? (() => { throw new Error('JWT_SECRET is required in production'); })() : 'development-only-secret'),
    });
  }

  async validate(payload: { sub?: unknown }) {
    if (typeof payload.sub !== 'string') throw new UnauthorizedException();
    const employee = await this.employees.findOneBy({ id: payload.sub });
    if (!employee || !employee.isActive) throw new UnauthorizedException();
    return {
      id: employee.id,
      employeeCode: employee.employeeCode,
      role: employee.role,
    };
  }
}
