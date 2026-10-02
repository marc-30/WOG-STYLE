/**
 * Change le mot de passe admin — node scripts/admin-password.mjs
 * Demande le nouveau mot de passe et affiche la requête SQL à exécuter dans phpMyAdmin.
 */
import bcrypt from 'bcryptjs'
import readline from 'readline'

const EMAIL = 'admin@wog-style.com'

const rl = readline.createInterface({ input: process.stdin, output: process.stdout, terminal: process.stdin.isTTY })
rl._writeToOutput = s => { if (!rl.muted) rl.output.write(s) }
const lignes = rl[Symbol.asyncIterator]()

// Saisie masquée
const ask = async q => {
  rl.muted = false
  rl.output.write(q)
  rl.muted = true
  const { value = '' } = await lignes.next()
  rl.output.write('\n')
  return value
}

const mdp = await ask('Nouveau mot de passe : ')
const confirmation = await ask('Confirmer : ')
rl.close()

if (mdp !== confirmation) { console.error('Les mots de passe ne correspondent pas.'); process.exit(1) }
if (mdp.length < 10) { console.error('10 caractères minimum.'); process.exit(1) }

const hash = await bcrypt.hash(mdp, 12)
console.log('\nRequête à exécuter dans phpMyAdmin (onglet SQL) :\n')
console.log(`UPDATE utilisateurs SET motDePasse='${hash}' WHERE email='${EMAIL}';\n`)
