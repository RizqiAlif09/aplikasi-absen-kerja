import { IsIn, IsInt, IsNumber, IsOptional, IsString, Length, Max, Min } from 'class-validator';
export class EmployeeDto {
  @IsString() @Length(1, 64) employeeCode: string;
  @IsString() @Length(1, 255) name: string;
  @IsString() @Length(4, 12) pin: string;
  @IsIn(['worker', 'admin']) role: 'worker' | 'admin';
  @IsOptional() @IsString() jobTitle?: string;
  @IsOptional() @IsString() locationId?: string;
}
export class LocationDto {
  @IsString() name: string;
  @IsOptional() @IsString() address?: string;
  @IsNumber() @Min(-90) @Max(90) latitude: number;
  @IsNumber() @Min(-180) @Max(180) longitude: number;
  @IsInt() @Min(1) radiusM: number;
}
export class ScheduleDto {
  @IsOptional() @IsString() locationId?: string;
  @IsString() checkInOpen: string;
  @IsString() checkInLateAfter: string;
  @IsString() checkInCutoff: string;
  @IsString() checkoutOpen: string;
  @IsString() overtimeAfter: string;
}
export class ReviewDto {
  @IsIn(['approved', 'rejected']) status: 'approved' | 'rejected';
  @IsString() @Length(1, 1000) reviewNote: string;
}
