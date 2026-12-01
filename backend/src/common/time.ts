export function serverNowInJakarta(): Date { return new Date(); }
export function workDateJakarta(now = new Date()) {
  const parts = new Intl.DateTimeFormat('en-CA', { timeZone: 'Asia/Jakarta', year: 'numeric', month: '2-digit', day: '2-digit' }).formatToParts(now);
  const get = (type: string) => parts.find((p) => p.type === type)?.value;
  return `${get('year')}-${get('month')}-${get('day')}`;
}
export function minutesInJakarta(now: Date) {
  const parts = new Intl.DateTimeFormat('en-US', { timeZone: 'Asia/Jakarta', hour: '2-digit', minute: '2-digit', second: '2-digit', hour12: false }).formatToParts(now);
  const get = (type: string) => Number(parts.find((p) => p.type === type)?.value || 0);
  return get('hour') * 3600 + get('minute') * 60 + get('second');
}
export function haversineMeters(lat1: number, lon1: number, lat2: number, lon2: number) {
  const r = 6371000;
  const p = (n: number) => n * Math.PI / 180;
  const dLat = p(lat2 - lat1), dLon = p(lon2 - lon1);
  const a = Math.sin(dLat / 2) ** 2 + Math.cos(p(lat1)) * Math.cos(p(lat2)) * Math.sin(dLon / 2) ** 2;
  return r * 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
}
