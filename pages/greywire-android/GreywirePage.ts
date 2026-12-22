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
     * (UiScrollable.scrollIntoView missed elements in Compose rows).
     */
    async scrollTo(id: string) {
        const el = this.rid(id);
        const { width, height } = await driver.getWindowSize();
        const area = { left: width * 0.1, top: height * 0.3, width: width * 0.8, height: height * 0.4 };
        for (const direction of ['down', 'up']) {
            let before = '';
            for (let i = 0; i < 15; i++) {
                if (await el.isDisplayed()) return el;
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
}

/** Stops the app, clears its data (so it starts signed out) and starts it again. */
export async function freshStart(): Promise<void> {
    await driver.terminateApp(GREYWIRE_APP_ID);
    await driver.execute('mobile: clearApp', { appId: GREYWIRE_APP_ID });
    await driver.activateApp(GREYWIRE_APP_ID);
}
