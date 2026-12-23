import mysql from 'mysql2/promise';
import LoginPage from '../../pages/web/LoginPage';
import GreywireClaimPage from '../../pages/web/GreywireClaimPage';
import TestUsers from '../data/testUsers';

/**
 * Greywire community (community.greywirestudio.com in production).
 *
 * One backend serves Prosaurus and Greywire, with shared accounts. Any full
 * account can use Greywire (members-only until 2026-11-18). Claiming a
 * registered pedal serial makes someone a member, free of limits. Rooms,
 * sessions and bands stay on the site they were made on.
 *
 * The browser tests need a Greywire host: GREYWIRE_BASE_URL, e.g.
 * https://local.greywirestudio.com:8443 for the local Docker test environment
 * (the wdio config maps that name to 127.0.0.1). API calls go to BASE_URL
 * with an X-Site header instead, the way the native apps pick a site.
 * The whole suite is skipped when GREYWIRE_BASE_URL is not set.
 *
 * The claim route allows 10 failed claims per user per hour, counted in the
 * backend's memory. Each run uses two of testuser's and one of testadmin's,
 * so after five runs in an hour the claims fail with "Too many attempts";
 * restarting the backend container resets the count.
 */

const GREYWIRE_BASE_URL = process.env.GREYWIRE_BASE_URL;
const API_BASE = (process.env.BASE_URL || '').replace(/\/$/, '');
const MODEL = 'BreakTest Pedal';

type Site = 'greywire' | 'prosaurus';

// A random serial in the 16-hex-digit format, starting BE57 so leftovers are easy to spot
function newSerial(): string {
    let hex = 'BE57';
    while (hex.length < 16) hex += Math.floor(Math.random() * 16).toString(16).toUpperCase();
    return hex;
}

async function withDb<T>(fn: (conn: mysql.Connection) => Promise<T>): Promise<T> {
    const conn = await mysql.createConnection({
        host: process.env.TEST_DB_HOST,
        port: Number(process.env.TEST_DB_PORT),
        user: process.env.TEST_DB_USER,
        password: process.env.TEST_DB_PASS,
        database: process.env.TEST_DB_NAME,
    });
    try {
        return await fn(conn);
    } finally {
        await conn.end();
    }
}

// Pedals are registered at build time, so the test adds them straight to the registry
async function registerPedal(serial: string): Promise<void> {
    await withDb(conn => conn.execute(
        'INSERT INTO greywire_pedals (model, serial, notes) VALUES (?, ?, ?)',
        [MODEL, serial, 'Added by BreakTest greywire.spec.ts']
    ));
}

// Puts the test users back to non-members who have never used Greywire
async function resetGreywireState(): Promise<void> {
    await withDb(async conn => {
        const handles = [TestUsers.admin.handle, TestUsers.standard.handle];
        await conn.query(
            `DELETE FROM greywire_pedals WHERE model = ? OR claimed_by IN (SELECT id FROM users WHERE handle IN (?))`,
            [MODEL, handles]
        );
        await conn.query(
            'UPDATE users SET greywire_granted_at = NULL, greywire_granted_by = NULL, greywire_joined_at = NULL WHERE handle IN (?)',
            [handles]
        );
        await conn.query(
            `DELETE ur FROM users_rooms ur
             JOIN chat_rooms r ON r.id = ur.room_id AND r.site = 'greywire'
             JOIN users u ON u.id = ur.user_id AND u.handle IN (?)`,
            [handles]
        );
        await conn.query(
            `DELETE FROM bands WHERE name LIKE 'BreakTest Greywire Band%'`
        );
    });
}

// Logs in through the API and returns the jwtToken cookie for later calls
async function apiLogin(handle: string, password: string): Promise<string> {
    const res = await fetch(`${API_BASE}/api/auth/login`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ handle, password }),
    });
    if (res.status !== 200) throw new Error(`API login for ${handle} failed: ${res.status}`);
    const cookie = (res.headers.getSetCookie?.() || [res.headers.get('set-cookie') || ''])
        .map(c => c.split(';')[0])
        .find(c => c.startsWith('jwtToken='));
    if (!cookie) throw new Error(`API login for ${handle} set no jwtToken cookie`);
    return cookie;
}

async function api(site: Site, cookie: string, path: string, init: { method?: string; body?: unknown } = {}) {
    const res = await fetch(`${API_BASE}${path}`, {
        method: init.method || 'GET',
        headers: {
            'Content-Type': 'application/json',
            'X-Site': site,
            Cookie: cookie,
        },
        body: init.body === undefined ? undefined : JSON.stringify(init.body),
    });
    const text = await res.text();
    let body: any = null;
    try { body = JSON.parse(text); } catch { body = text; }
    return { status: res.status, body };
}

describe('Breakroom Web - Greywire community', function () {
    let adminCookie = '';
    let userCookie = '';
    const adminSerial = newSerial();
    const userSerial = newSerial();

    before(async function () {
        if (!GREYWIRE_BASE_URL) {
            console.log('GREYWIRE_BASE_URL is not set; skipping the Greywire suite');
            this.skip();
        }
        await resetGreywireState();
        await registerPedal(adminSerial);
        await registerPedal(userSerial);
        adminCookie = await apiLogin(TestUsers.admin.handle, TestUsers.admin.password);
        userCookie = await apiLogin(TestUsers.standard.handle, TestUsers.standard.password);
    });

    after(async () => {
        if (GREYWIRE_BASE_URL) await resetGreywireState();
    });

    // ─── Access: open to any full account ──────────────────────────────────────

    describe('access', () => {
        it('should let a non-member in and put them in the starter rooms', async () => {
            const res = await api('greywire', adminCookie, '/api/chat/rooms');
            expect(res.status).toBe(200);
            const names = res.body.rooms.map((r: any) => r.name).sort();
            expect(names).toEqual(['Gear and Tone', 'General', 'Gigs and Bands']);
        });

        it('should refuse someone who is not signed in', async () => {
            const res = await api('greywire', '', '/api/chat/rooms');
            expect(res.status).toBe(401);
        });

        it('should still let the same user use Prosaurus', async () => {
            const res = await api('prosaurus', adminCookie, '/api/chat/rooms');
            expect(res.status).toBe(200);
        });

        it('should report a non-member in the membership endpoint', async () => {
            const res = await api('greywire', adminCookie, '/api/greywire/membership');
            expect(res.status).toBe(200);
            expect(res.body.member).toBe(false);
            expect(res.body.pedals).toEqual([]);
        });
    });

    // ─── Claiming a pedal serial ───────────────────────────────────────────────

    describe('claiming', () => {
        it('should reject a serial in the wrong format', async () => {
            const res = await api('greywire', adminCookie, '/api/greywire/claim', { method: 'POST', body: { serial: 'not-a-serial' } });
            expect(res.status).toBe(400);
        });

        it('should reject a serial that is not on record', async () => {
            const res = await api('greywire', adminCookie, '/api/greywire/claim', { method: 'POST', body: { serial: newSerial() } });
            expect(res.status).toBe(404);
        });

        it('should claim a registered serial and make the user a member', async () => {
            // Spaced into groups of four, the way it might be copied off a label
            const spaced = adminSerial.match(/.{4}/g)!.join(' ');
            const res = await api('greywire', adminCookie, '/api/greywire/claim', { method: 'POST', body: { serial: spaced } });
            expect(res.status).toBe(201);
            expect(res.body.membership.member).toBe(true);
            expect(res.body.membership.pedals.map((p: any) => p.serial)).toContain(adminSerial);
        });

        it('should not let another user claim the same serial', async () => {
            const res = await api('greywire', userCookie, '/api/greywire/claim', { method: 'POST', body: { serial: adminSerial } });
            expect(res.status).toBe(409);
            const membership = await api('greywire', userCookie, '/api/greywire/membership');
            expect(membership.body.member).toBe(false);
        });
    });

    // ─── Content stays on its own site ─────────────────────────────────────────

    describe('content separation', () => {
        it('should show only the Greywire rooms on the Greywire site', async () => {
            const res = await api('greywire', adminCookie, '/api/chat/rooms');
            expect(res.status).toBe(200);
            const names = res.body.rooms.map((r: any) => r.name).sort();
            expect(names).toEqual(['Gear and Tone', 'General', 'Gigs and Bands']);
        });

        it('should keep Greywire rooms off the Prosaurus site', async () => {
            const greywire = await api('greywire', adminCookie, '/api/chat/rooms');
            const prosaurus = await api('prosaurus', adminCookie, '/api/chat/rooms');
            const greywireIds = new Set(greywire.body.rooms.map((r: any) => r.id));
            expect(prosaurus.body.rooms.length).toBeGreaterThan(0);
            expect(prosaurus.body.rooms.filter((r: any) => greywireIds.has(r.id))).toEqual([]);
        });

        it('should keep a band made on Greywire off Prosaurus', async () => {
            const name = `BreakTest Greywire Band ${Date.now()}`;
            const created = await api('greywire', adminCookie, '/api/bands', { method: 'POST', body: { name } });
            expect(created.status).toBe(201);

            const greywire = await api('greywire', adminCookie, '/api/bands');
            const prosaurus = await api('prosaurus', adminCookie, '/api/bands');
            expect(greywire.body.bands.map((b: any) => b.name)).toContain(name);
            expect(prosaurus.body.bands.map((b: any) => b.name)).not.toContain(name);
        });
    });

    // ─── The Greywire site in the browser ──────────────────────────────────────

    describe('claim page', () => {
        before(async () => {
            await browser.setWindowSize(1280, 800);
            await browser.url(GREYWIRE_BASE_URL!);
            await browser.deleteCookies();
        });

        it('should open the community for a signed-in non-member', async () => {
            await browser.url(`${GREYWIRE_BASE_URL}/login`);
            await LoginPage.login(TestUsers.standard.handle, TestUsers.standard.password);
            await browser.waitUntil(async () => !(await browser.getUrl()).includes('/login'), {
                timeout: 15000,
                timeoutMsg: 'Expected to leave the login page after logging in',
            });
            await browser.url(`${GREYWIRE_BASE_URL}/chat`);
            await browser.waitUntil(async () => (await $('body').getText()).includes('# General'), {
                timeout: 15000,
                timeoutMsg: 'Expected the Greywire rooms in the chat sidebar',
            });
            expect(await browser.getUrl()).toContain('/chat');
        });

        it('should invite a non-member to claim a pedal', async () => {
            await browser.url(`${GREYWIRE_BASE_URL}/claim`);
            await GreywireClaimPage.heading.waitForDisplayed({ timeout: 10000 });
            expect(await GreywireClaimPage.heading.getText()).toBe('Claim your pedal');
        });

        it('should show an error for a serial that is already claimed', async () => {
            await GreywireClaimPage.claim(adminSerial);
            await GreywireClaimPage.errorMessage.waitForDisplayed({ timeout: 10000 });
            expect(await GreywireClaimPage.errorMessage.getText()).toContain('already been claimed');
            // Second-hand pedals: the form offers to ask the owner
            await $('button=Request a transfer').waitForDisplayed({ timeout: 10000 });
        });

        it('should claim a pedal and open the community', async () => {
            await GreywireClaimPage.serialInput.clearValue();
            await GreywireClaimPage.claim(userSerial);
            await browser.waitUntil(async () => (await GreywireClaimPage.heading.getText()) === "You're in!", {
                timeout: 10000,
                timeoutMsg: 'Expected the claim to succeed',
            });

            await GreywireClaimPage.continueLink.click();
            await browser.waitUntil(async () => (await browser.getUrl()).includes('/chat'), { timeout: 10000 });
            await browser.waitUntil(async () => {
                const text = await $('body').getText();
                return ['# General', '# Gear and Tone', '# Gigs and Bands'].every(room => text.includes(room));
            }, { timeout: 15000, timeoutMsg: 'Expected the Greywire rooms in the chat sidebar' });
        });
    });
});
