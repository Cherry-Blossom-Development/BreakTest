import path from 'path';
import { execSync } from 'child_process';
import dotenv from 'dotenv';
import BreakroomReporter from '../reporters/BreakroomReporter';

const rootDir = path.resolve(__dirname, '..');

// Load environment variables — TEST_ENV selects the target environment (dev | production)
const testEnv = process.env.TEST_ENV || 'dev';
dotenv.config({ path: path.join(rootDir, `.env.test.${testEnv}`) });

// WebdriverIO's built-in driver manager detects the installed Chrome version by shelling
// out to `chrome.exe --version`. If Chrome is already running under the same profile,
// that command just re-activates the existing window and prints nothing — detection
// silently fails and wdio falls back to the "stable" chromedriver release, which can be
// newer than what's actually installed ("session not created: ... only supports Chrome
// version X"). Reading the version from the binary's file metadata sidesteps that.
function detectInstalledChromeVersion(): string | undefined {
    if (process.platform !== 'win32') return undefined;
    try {
        const chromePath = 'C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe';
        const output = execSync(
            `powershell -NoProfile -Command "(Get-Item '${chromePath}').VersionInfo.ProductVersion"`,
            { encoding: 'utf8' }
        );
        return output.trim() || undefined;
    } catch {
        return undefined;
    }
}

const chromeVersion = detectInstalledChromeVersion();

// The Greywire community suite (test/web/greywire.spec.ts) opens the app as
// local.greywirestudio.com so it runs in Greywire mode. Point that name at
// this machine, where the local Docker test environment listens, without
// needing a hosts-file entry.
const greywireHostRule = '--host-resolver-rules=MAP local.greywirestudio.com 127.0.0.1';

export const config = {
    //
    // ====================
    // Runner Configuration
    // ====================
    runner: 'local',
    autoCompileOpts: {
        autoCompile: true,
        tsNodeOpts: {
            project: path.join(rootDir, 'tsconfig.json'),
            transpileOnly: true,
        },
    },

    //
    // ==================
    // Specify Test Files
    // ==================
    specs: [
        path.join(rootDir, 'test', 'web', '**', '*.spec.ts'),
    ],
    exclude: [],

    //
    // ============
    // Capabilities
    // ============
    maxInstances: 1,
    capabilities: [
        {
            browserName: 'chrome',
            ...(chromeVersion ? { browserVersion: chromeVersion } : {}),
            'goog:chromeOptions': {
                // Fake mic flags let live-recording tests (Sessions) call getUserMedia
                // without a real device or an OS permission prompt blocking the run.
                args: process.env.HEADLESS === 'true'
                    ? ['--headless', '--window-size=1400,900', '--disable-gpu', '--ignore-certificate-errors', '--use-fake-ui-for-media-stream', '--use-fake-device-for-media-stream', greywireHostRule]
                    : ['--ignore-certificate-errors', '--use-fake-ui-for-media-stream', '--use-fake-device-for-media-stream', greywireHostRule],
            },
            acceptInsecureCerts: true,
        },
    ],

    //
    // ===================
    // Test Configurations
    // ===================
    logLevel: 'info',
    bail: 0,
    baseUrl: process.env.BASE_URL || 'https://dev.prosaurus.com',
    waitforTimeout: 10000,
    connectionRetryTimeout: 120000,
    connectionRetryCount: 3,

    //
    // Framework
    // =========
    framework: 'mocha',
    mochaOpts: {
        ui: 'bdd',
        timeout: 60000,
    },

    //
    // Reporters
    // =========
    reporters: [
        'spec',
        [
            'allure',
            {
                outputDir: 'allure-results',
                disableWebdriverStepsReporting: true,
                disableWebdriverScreenshotsReporting: false,
            },
        ],
        [
            BreakroomReporter,
            {
                platform: 'web',
            },
        ],
    ],

    //
    // Hooks
    // =====

    afterTest: async function (test: any, context: any, { error, passed }: { error?: Error; passed: boolean }) {
        if (!passed) {
            await browser.takeScreenshot();
        }
    },
};
