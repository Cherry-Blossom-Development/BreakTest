import BasePage from '../android/BasePage';

export const GREYWIRE_APP_ID = 'com.cherryblossomdev.greywire';

/**
 * Base for the Greywire Studio app's screens. Elements are found by their
 * Compose testTag, which the app exposes as the resource-id (no package prefix).
 */
export default class GreywirePage extends BasePage {
    /**
     * Scrolls the screen until the element with this tag shows: down to the
     * end first, then back up. Scrolls the middle of the window rather than an
     * element, and finds the end by the screen not changing, since Compose
     * screens don't always expose a scrollable node or report the end
(UiScrollable.scrollIntoView missed elements in Compose rows). An element
     * with only a sliver on screen counts as displayed, but a tap on it misses,
     * so it keeps going until there's enough to tap.
     */
    async scrollTo(id: string) {
        const el = this.rid(id);
        const { width, height } = await driver.getWindowSize();
        const area = { left: width * 0.1, top: height * 0.3, width: width * 0.8, height: height * 0.4 };
        for (const direction of ['down', 'up']) {
            let before = '';
            for (let i = 0; i < 15; i++) {
                if (await el.isDisplayed() && (await el.getSize('height')) >= 40) return el;
                const source = await driver.getPageSource();
                if (source === before) break; // this end reached
                before = source;
                await driver.execute('mobile: scrollGesture', { ...area, direction, percent: 1.0 });
            }
        }
        await el.waitForDisplayed({ timeout: 3000 });
        return el;
    }

    /** Whether some element shows exactly this text (StatusPill text is upper case). */
    async hasText(text: string, timeout = 10000): Promise<boolean> {
        try {
            await $(`android=new UiSelector().text("${text}")`).waitForDisplayed({ timeout });
            return true;
        } catch {
            return false;
        }
    }

    async isShown(id: string, timeout = 10000): Promise<boolean> {
        try {
            await this.rid(id).waitForDisplayed({ timeout });
            return true;
        } catch {
            return false;
        }
    }

    /** The element with this tag, for specs. */
    el(id: string) { return this.rid(id); }

    async tap(id: string, timeout = 15000): Promise<void> {
        await this.rid(id).waitForDisplayed({ timeout });
        await this.rid(id).click();
    }

    /** Scrolls to the element with this tag and taps it. */
    async scrollTap(id: string): Promise<void> {
        await (await this.scrollTo(id)).click();
    }

    /**
     * Scrolls to a text field and replaces what's in it. Checks the result and
     * tries again: on a field that already has text, the driver can type
     * before Compose has cleared it, which adds to the old text instead.
     */
    async fill(id: string, text: string): Promise<void> {
        const field = await this.scrollTo(id);
        for (let attempt = 1; ; attempt++) {
            await field.setValue(text);
            try {
                await browser.waitUntil(async () => (await this.rid(id).getText()) === text, { timeout: 2000, interval: 200 });
                break;
            } catch {
                if (attempt === 3) throw new Error(`"${id}" has "${await this.rid(id).getText()}" instead of "${text}"`);
            }
        }
        await this.hideKeyboard();
    }

    /** Waits until the element with this tag contains the text. */
    async hasTextIn(id: string, text: string): Promise<void> {
        await browser.waitUntil(async () => (await this.rid(id).isExisting()) && (await this.rid(id).getText()).includes(text), {
            timeout: 15000, interval: 300, timeoutMsg: `"${id}" never showed "${text}"`,
        });
    }

    /** Opens a dropdown field and picks the option with this label. */
    async pick(id: string, label: string): Promise<void> {
        await this.scrollTap(id);
        const option = $(`android=new UiSelector().text("${label}")`);
        await option.waitForDisplayed({ timeout: 10000 });
        await option.click();
    }

    /**
     * Waits until no element has this tag. Searches again each time:
     * waitForDisplayed({ reverse: true }) asks about the element it already
     * found, and UiAutomator2 takes 10 seconds to say one is stale.
     */
    async waitGone(id: string, timeout = 15000): Promise<void> {
        await browser.waitUntil(async () => (await this.rids(id).length) === 0, {
            timeout, interval: 300, timeoutMsg: `"${id}" is still there after ${timeout}ms`,
        });
    }
}

/** Stops the app, clears its data (so it starts signed out) and starts it again. */
export async function freshStart(): Promise<void> {
    await driver.terminateApp(GREYWIRE_APP_ID);
    await driver.execute('mobile: clearApp', { appId: GREYWIRE_APP_ID });
    // Clearing takes the permissions back, and the app would ask for this one over Home
    // (Android 13+; older versions don't have it)
    await driver.execute('mobile: changePermissions', {
        appPackage: GREYWIRE_APP_ID, permissions: 'android.permission.POST_NOTIFICATIONS', action: 'grant',
    }).catch(() => undefined);
    await driver.activateApp(GREYWIRE_APP_ID);
    // Android sometimes finishes removing the old app a moment late and kills the
    // new one with it ("Destroy timeout of remove-task"), so check that it stayed up
    await browser.pause(1500);
    if (await driver.queryAppState(GREYWIRE_APP_ID) !== 4) await driver.activateApp(GREYWIRE_APP_ID);
}
