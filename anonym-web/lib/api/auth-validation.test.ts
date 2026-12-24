import { describe, expect, it } from 'vitest';
import { loginSchema, registerSchema } from './auth-validation';

describe('authentication form validation', () => {
  it('accepts registration with only username and a non-empty password', () => {
    expect(registerSchema.safeParse({ username: 'alice', password: 'a' }).success).toBe(true);
  });

  it('accepts login with username and a non-empty password', () => {
    expect(loginSchema.safeParse({ username: 'alice', password: 'a' }).success).toBe(true);
  });
});
