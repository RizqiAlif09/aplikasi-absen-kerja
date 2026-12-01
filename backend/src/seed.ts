import 'dotenv/config';
import 'reflect-metadata';
import { NestFactory } from '@nestjs/core';
import { AppModule } from './app.module';
import { getRepositoryToken } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import * as bcrypt from 'bcrypt';
import { Employee } from './entities/employee.entity';

async function seed() {
  const required = ['SEED_WORKER_CODE', 'SEED_WORKER_PIN', 'SEED_ADMIN_CODE', 'SEED_ADMIN_PIN'];
  const missing = required.filter((name) => !process.env[name]);
  if (missing.length) throw new Error(`Seed aborted: missing environment variables: ${missing.join(', ')}`);

  const app = await NestFactory.createApplicationContext(AppModule);
  const repo = app.get<Repository<Employee>>(getRepositoryToken(Employee));
  for (const [codeName, pinName, name, role] of [
    ['SEED_WORKER_CODE', 'SEED_WORKER_PIN', 'Seed Worker', 'worker'],
    ['SEED_ADMIN_CODE', 'SEED_ADMIN_PIN', 'Seed Admin', 'admin'],
  ] as const) {
    const code = process.env[codeName]!;
    let employee = await repo.findOne({ where: { employeeCode: code } });
    if (!employee) {
      employee = repo.create({ employeeCode: code, name, role, pinHash: await bcrypt.hash(process.env[pinName]!, 12), isActive: true });
      await repo.save(employee);
      console.log(`Seeded ${role}: ${code}`);
    } else {
      employee.pinHash = await bcrypt.hash(process.env[pinName]!, 12);
      await repo.save(employee);
      console.log(`Updated seed ${role}: ${code}`);
    }
  }
  await app.close();
}

seed().catch((error) => { console.error(error.message); process.exit(1); });
