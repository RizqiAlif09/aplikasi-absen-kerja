import { haversineMeters, minutesInJakarta, workDateJakarta } from './time';

describe('time and distance utilities', () => {
  it('calculates Jakarta work date', () => {
    expect(workDateJakarta(new Date('2026-12-01T18:00:00Z'))).toBe('2026-12-02');
  });
  it('calculates Jakarta time', () => {
    expect(minutesInJakarta(new Date('2026-12-01T01:00:00Z'))).toBe(8 * 3600);
  });
  it('uses Haversine for identical coordinates', () => {
    expect(haversineMeters(-6.2, 106.8, -6.2, 106.8)).toBe(0);
  });
});
