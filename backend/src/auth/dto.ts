import { IsString, Length, Matches } from 'class-validator';

export class LoginDto {
  @IsString() @Length(1, 64) employeeCode: string;
  @IsString() @Length(4, 12) pin: string;
}

export class ChangePinDto {
  @IsString() @Length(4, 12) currentPin: string;
  @IsString() @Length(4, 12) @Matches(/^\d+$/) newPin: string;
}
