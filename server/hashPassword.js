import bcrypt from 'bcryptjs';

const password = process.argv[2];
const rounds = Number(process.env.BCRYPT_ROUNDS || 10);

if (!password) {
  console.error('Cách dùng: npm run hash-password -- "<mat_khau>"');
  process.exit(1);
}

const hash = await bcrypt.hash(password, rounds);
console.log(hash);
