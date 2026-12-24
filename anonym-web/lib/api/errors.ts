export class ApiError extends Error {
  status: number;
  code?: string;

  constructor(message: string, status: number, code?: string) {
    super(message);
    this.name = 'ApiError';
    this.status = status;
    this.code = code;
  }
}

export function getFrenchError(error: unknown, fallback = 'Une erreur est survenue. Réessaie dans quelques instants.') {
  if (error instanceof ApiError) {
    if (error.code === 'LINK_INACTIVE') return 'Ce lien ne reçoit pas de nouveaux messages pour le moment.';
    if (error.code === 'LINK_NOT_FOUND' || error.code === 'PROFILE_NOT_FOUND') return 'Ce profil est introuvable.';
    if (error.status === 429) return 'Trop de tentatives. Réessaie plus tard.';
    if (error.code === 'INVALID_REFRESH' || error.code === 'EXPIRED_REFRESH') return 'Ta session a expiré. Reconnecte-toi pour continuer.';
    if (error.status === 401) return error.message || 'Identifiants invalides.';
    if (error.status === 403) return 'Tu n’as pas l’autorisation de réaliser cette action.';
    if (error.message) return error.message;
  }
  return fallback;
}
