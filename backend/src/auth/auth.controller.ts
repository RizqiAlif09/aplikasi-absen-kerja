import {
  BadRequestException,
  Body,
  Controller,
  Get,
  Post,
  UnauthorizedException,
  UseGuards,
} from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { JwtService } from '@nestjs/jwt';
import * as bcrypt from 'bcrypt';
import { Employee } from '../entities/employee.entity';
import { ChangePinDto, LoginDto } from './dto';
import { JwtAuthGuard } from './jwt.guard';
import { CurrentUser } from '../common/decorators';
import { Throttle } from '@nestjs/throttler';

@Controller('auth')
export class AuthController {
  constructor(@InjectRepository(Employee) private employees: Repository<Employee>, private jwt: JwtService) {}
  @Post('login') @Throttle({ default: { limit: 5, ttl: 60000 } })
  async login(@Body() dto: LoginDto) {
    const employee = await this.employees.findOne({ where: { employeeCode: dto.employeeCode, isActive: true } });
    if (!employee || !(await bcrypt.compare(dto.pin, employee.pinHash))) throw new UnauthorizedException('Invalid credentials');
    const accessToken = await this.jwt.signAsync({ sub: employee.id, employeeCode: employee.employeeCode, role: employee.role });
    return { accessToken, user: { id: employee.id, employeeCode: employee.employeeCode, name: employee.name, role: employee.role, jobTitle: employee.jobTitle, location: employee.locationId ? { id: employee.locationId } : null } };
  }
  @Get('me') @UseGuards(JwtAuthGuard)
  async me(@CurrentUser() current: any) {
    const employee = await this.employees.findOneByOrFail({ id: current.id });
    return { id: employee.id, employeeCode: employee.employeeCode, name: employee.name, role: employee.role, jobTitle: employee.jobTitle, location: employee.locationId ? { id: employee.locationId } : null };
  }

  @Post('change-pin')
  @UseGuards(JwtAuthGuard)
  @Throttle({ default: { limit: 5, ttl: 60000 } })
  async changePin(@CurrentUser() current: { id: string }, @Body() dto: ChangePinDto) {
    const employee = await this.employees.findOneBy({
      id: current.id,
      isActive: true,
    });
    if (
      !employee ||
      !employee.isActive ||
      !(await bcrypt.compare(dto.currentPin, employee.pinHash))
    ) {
      throw new UnauthorizedException('PIN saat ini tidak sesuai.');
    }
    if (dto.currentPin === dto.newPin) {
      throw new BadRequestException('PIN baru harus berbeda dari PIN saat ini.');
    }

    employee.pinHash = await bcrypt.hash(dto.newPin, 12);
    await this.employees.save(employee);
    return { message: 'PIN berhasil diubah.' };
  }
}
