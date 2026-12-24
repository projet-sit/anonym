import { describe, expect, it } from 'vitest';
import { ApiError, getFrenchError } from './errors';

describe('API errors', () => {
  it('maps an inactive public link to a safe French message', () => {
    expect(getFrenchError(new ApiError('internal', 403, 'LINK_INACTIVE'))).toContain('ne reçoit pas');
  });

  it('does not expose a generic network error', () => {
    expect(getFrenchError(new Error('ECONNRESET'))).toContain('Une erreur est survenue');
  });
});
