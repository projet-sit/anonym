import { z } from 'zod';

const username = z.string().trim().regex(/^[a-zA-Z0-9_]{3,50}$/, '3 à 50 caractères : lettres, chiffres ou underscore.');
const password = z.string().min(1, 'Renseigne ton mot de passe.');

export const loginSchema = z.object({ username, password });
export const registerSchema = z.object({ username, password });
