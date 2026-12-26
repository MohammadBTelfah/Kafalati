import argon2 from 'argon2';

// OWASP's recommended argon2id settings; about 19 MiB per hash keeps small servers safe.
const OPTIONS: argon2.HashOptions = {
  type: argon2.argon2id,
  memoryCost: 19_456,
  timeCost: 2,
  parallelism: 1,
};

export const hashPassword = (password: string) => argon2.hash(password, OPTIONS);

let decoyHash: Promise<string> | undefined;

/** Without a stored hash it still does the work, so timing does not reveal unknown emails. */
export async function verifyPassword(hash: string | undefined, password: string) {
  if (hash !== undefined) return argon2.verify(hash, password);
  decoyHash ??= hashPassword('decoy');
  await argon2.verify(await decoyHash, password);
  return false;
}
