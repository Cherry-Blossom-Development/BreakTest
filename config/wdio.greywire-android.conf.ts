import path from 'path';
import dotenv from 'dotenv';
import BreakroomReporter from '../reporters/BreakroomReporter';

const rootDir = path.resolve(__dirname, '..');

// The Greywire Studio Android app (../GreywireAndroid), a separate app from the
// Prosaurus one. Its debug build talks to the backend in GreywireAndroid's
// environments/active.properties (the local Docker test backend by default),
// so TEST_ENV defaults to local here.
const testEnv = process.env.TEST_ENV || 'local';
dotenv.config({ path: path.join(rootDir, `.env.test.${testEnv}`) });

// For running specs on two emulators at once, one wdio process each: give each
// process its device (ANDROID_UDID, e.g. emulator-5556) and its own APPIUM_PORT.
const appiumPort = Number(process.env.APPIUM_PORT || 4723);

export const config = {
    //
    // ====================
    // Runner Configuration
    // ====================
    runner: 'local',
    autoCompileOpts: {
        autoCompile: true,
        tsNodeOpts: {
            project: './tsconfig.json',
            transpileOnly: true,
        },
    },

    //
    // ==================
    // Specify Test Files
    // ==================
    specs: [
        path.join(rootDir, 'test', 'greywire-android', '**', '*.spec.ts'),
    ],
    exclude: [],

    //
    // ============
    // Capabilities
    // ============
    maxInstances: 1,
    capabilities: [
        {
            platformName: 'Android',
            'appium:deviceName': process.env.DEVICE_NAME || 'Pixel_7_API_34',
            'appium:platformVersion': process.env.PLATFORM_VERSION || '14',
            'appium:automationName': 'UiAutomator2',
            ...(process.env.ANDROID_UDID ? { 'appium:udid': process.env.ANDROID_UDID } : {}),
            'appium:systemPort': 8200 + (appiumPort - 4723),
            // Without this Appium keeps an installed app with the same version
            // name, however old, instead of installing the APK
            'appium:enforceAppInstall': true,
            'appium:app': process.env.APP_PATH || path.resolve(
                rootDir, '..', 'GreywireAndroid', 'app', 'build', 'outputs', 'apk', 'debug', 'app-debug.apk'
            ),
            'appium:appPackage': 'com.cherryblossomdev.greywire',
            'appium:appActivity': '.MainActivity',
            'appium:noReset': false,
            'appium:fullReset': false,
            'appium:autoGrantPermissions': true,
            'appium:newCommandTimeout': 240,
        },
    ],

    //
    // ===================
    // Test Configurations
    // ===================
    logLevel: 'info',
    bail: 0,
    waitforTimeout: 30000,
    connectionRetryTimeout: 120000,
    connectionRetryCount: 3,

    //
    // Appium Service
    // ==============
    services: [
        [
            'appium',
            {
                args: {
                    address: '127.0.0.1',
                    port: appiumPort,
                },
                logPath: appiumPort === 4723 ? './logs' : `./logs/appium-${appiumPort}`,
            },
        ],
    ],
    port: appiumPort,

    //
    // Framework
    // =========
    framework: 'mocha',
    mochaOpts: {
        ui: 'bdd',
        timeout: 120000,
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
                platform: 'android', // suites are titled "Greywire Android - ..."
            },
        ],
    ],

    //
    // Hooks
    // =====
    afterTest: async function (test: any, context: any, { error, passed }: { error?: Error; passed: boolean }) {
        if (!passed) {
            await driver.takeScreenshot();
        }
    },
};
