import { Module } from '@nestjs/common';
import { APP_GUARD } from '@nestjs/core';
import { JwtModule } from '@nestjs/jwt';
import { AuthController } from './auth.controller';
import { JwtStrategy } from './jwt.strategy';
import { RolesGuard } from './roles.guard';
import { JwtAuthGuard } from './jwt.guard';
import { TypeOrmModule } from '@nestjs/typeorm';
import { Employee } from '../entities/employee.entity';
import { ThrottlerGuard } from '@nestjs/throttler';

@Module({
  imports: [TypeOrmModule.forFeature([Employee]), JwtModule.register({ secret: process.env.JWT_SECRET || (process.env.NODE_ENV === 'production' ? (() => { throw new Error('JWT_SECRET is required in production'); })() : 'development-only-secret'), signOptions: { expiresIn: (process.env.JWT_EXPIRES_IN || '15m') as any } })],
  controllers: [AuthController],
  providers: [JwtStrategy, RolesGuard, JwtAuthGuard, { provide: APP_GUARD, useClass: ThrottlerGuard }],
  exports: [JwtAuthGuard, RolesGuard],
})
export class AuthModule {}
