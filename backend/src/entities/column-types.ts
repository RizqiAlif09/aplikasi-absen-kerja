export const timestampColumnType = process.env.DATABASE_URL
  ? ('timestamptz' as const)
  : ('datetime' as const);
