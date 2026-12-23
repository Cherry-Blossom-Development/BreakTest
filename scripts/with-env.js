// Runs a command with environment variables set, on any shell. npm runs scripts
// with cmd on Windows, where the "NAME=value command" form doesn't work.
//
//   node scripts/with-env.js TEST_ENV=local wdio run ./config/wdio.web.conf.ts
const { spawn } = require('child_process');

const args = process.argv.slice(2);
const env = { ...process.env };
while (args.length && /^[A-Za-z_]\w*=/.test(args[0])) {
    const [name, ...value] = args.shift().split('=');
    env[name] = value.join('=');
}
if (!args.length) {
    console.error('Usage: node scripts/with-env.js NAME=value ... command [arguments]');
    process.exit(1);
}

// The shell finds wdio and ts-node in node_modules/.bin, which npm puts on the
// PATH (on Windows they're .cmd files, which only a shell can start)
const windows = process.platform === 'win32';
const quote = arg => (/^[\w@%+=:,./\\-]+$/.test(arg) ? arg
    : windows ? `"${arg.replace(/"/g, '\\"')}"` : `'${arg.replace(/'/g, `'\\''`)}'`);
const child = spawn(args.map(quote).join(' '), { stdio: 'inherit', shell: true, env });
child.on('exit', (code, signal) => process.exit(signal ? 1 : code));
