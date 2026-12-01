import { IsBoolean, IsIn, IsNumber, IsOptional, IsString, Length, Max, Min } from 'class-validator';
export class EventDto {
  @IsIn(['check_in', 'check_out']) type: 'check_in' | 'check_out';
  @IsNumber() @Min(-90) @Max(90) latitude: number;
  @IsNumber() @Min(-180) @Max(180) longitude: number;
  @IsNumber() @Min(0) accuracyM: number;
  @IsBoolean() isMocked: boolean;
  @IsString() @Length(1, 128) idempotencyKey: string;
  @IsBoolean() livenessPassed: boolean;
}
export class CorrectionDto {
  @IsString() attendanceId: string;
  @IsString() @Length(3, 1000) reason: string;
  @IsOptional() @IsString() @Length(1, 255) attachmentName?: string;
}
