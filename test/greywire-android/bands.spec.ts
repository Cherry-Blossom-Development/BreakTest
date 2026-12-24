import { signInFresh } from '../../pages/greywire-android/HomePage';
import SessionsPage from '../../pages/greywire-android/SessionsPage';
import { ApiUser, TEST_PREFIX, rows, userId, withDb } from '../../utils/greywireTestData';
import TestUsers from '../data/testUsers';

/**
 * Bands, set lists and the band page as testmember. Bands start with
 * "BreakTest" and are removed before and after. The test backend writes its
 * emails to files instead of sending them (Breakroom's aws-ses-email.js).
 */
describe('Greywire Android - Bands', () => {
    let me: number;
    let other: number;
    const run = Date.now().toString(36);
    const text = (name: string) => `${TEST_PREFIX} ${name} ${run}`;

    const clear = () => withDb(async conn => {
        await conn.query('DELETE FROM bands WHERE created_by IN (?) AND name LIKE ?', [[me, other], `${TEST_PREFIX}%`]);
        // The notifications from inviting testadmin
        await conn.query(
            `DELETE FROM notifications WHERE user_id = ? AND notif_id IN (
                SELECT nt.id FROM notification_types nt JOIN event_types et ON et.id = nt.event_id WHERE et.type = 'band_invite')`, [other]);
    });

    /** A Greywire band, its owner and, optionally, testmember's place in it. */
    async function addBand(name: string, owner: number, myStatus?: 'active' | 'invited'): Promise<number> {
        return withDb(async conn => {
            const [made]: any = await conn.query("INSERT INTO bands (name, created_by, site) VALUES (?, ?, 'greywire')", [name, owner]);
            await conn.query("INSERT INTO band_members (band_id, user_id, role, status, joined_at) VALUES (?, ?, 'owner', 'active', NOW())", [made.insertId, owner]);
            if (myStatus) {
                await conn.query('INSERT INTO band_members (band_id, user_id, status, invited_by) VALUES (?, ?, ?, ?)', [made.insertId, me, myStatus, owner]);
            }
            return made.insertId;
        });
    }

    const myStatus = async (band: number) =>
        (await rows('SELECT status FROM band_members WHERE band_id = ? AND user_id = ?', [band, me]))[0]?.status;

    async function openBand(id: number): Promise<void> {
        await SessionsPage.open('bands');
        await SessionsPage.scrollTap(`band-${id}`);
        await SessionsPage.el('band-name').waitForDisplayed({ timeout: 15000 });
    }

    before(async () => {
        me = await userId(TestUsers.member.handle);
        other = await userId(TestUsers.admin.handle);
        await clear();
        await signInFresh(TestUsers.member.handle, TestUsers.member.password);
    });

    after(async () => {
        await clear();
    });

    it('should create a band, edit it and delete it', async () => {
        await SessionsPage.open('bands');
        await SessionsPage.scrollTap('create-band-button');
        await SessionsPage.fill('band-form-name-input', text('band'));
        await SessionsPage.fill('band-form-description-input', 'Made by a test');
        await SessionsPage.scrollTap('band-form-save-button');
        await SessionsPage.waitGone('band-form-screen');
        const [band] = await rows('SELECT id, site, created_by FROM bands WHERE name = ?', [text('band')]);
        expect(band).toEqual({ id: band.id, site: 'greywire', created_by: me });

        await openBand(band.id);
        await SessionsPage.scrollTap('edit-band-button');
        await SessionsPage.fill('band-form-name-input', text('renamed band'));
        await SessionsPage.scrollTap('band-form-save-button');
        await SessionsPage.waitGone('band-form-screen');
        expect((await rows('SELECT name FROM bands WHERE id = ?', [band.id]))[0].name).toBe(text('renamed band'));

        await SessionsPage.scrollTap('delete-band-button');
        await SessionsPage.tap('confirm-button');
        await SessionsPage.waitGone('band-detail-screen');
        expect(await rows('SELECT id FROM bands WHERE id = ?', [band.id])).toEqual([]);
    });

    it('should accept an invite and leave the band', async () => {
        const band = await addBand(text('theirs'), other, 'invited');
        await SessionsPage.open('bands');
        await SessionsPage.scrollTap(`accept-band-${band}`);
        await SessionsPage.waitGone(`band-invite-${band}`);
        expect(await myStatus(band)).toBe('active');

        await openBand(band);
        await SessionsPage.scrollTap('leave-band-button');
        await SessionsPage.tap('confirm-button');
        await SessionsPage.waitGone('band-detail-screen');
        expect(await myStatus(band)).not.toBe('active');
    });

    it('should decline an invite', async () => {
        const band = await addBand(text('declined'), other, 'invited');
        await SessionsPage.open('bands');
        await SessionsPage.scrollTap(`decline-band-${band}`);
        await SessionsPage.waitGone(`band-invite-${band}`);
        expect(await myStatus(band)).not.toBe('active');
    });

    it('should invite by username and by email', async () => {
        const band = await addBand(text('invites'), me);
        const address = `breaktest-${run}@example.com`;
        const [invited] = await rows('SELECT handle, email FROM users WHERE id = ?', [other]);
        const admin = await ApiUser.signIn(TestUsers.admin.handle, TestUsers.admin.password);
        const emailTo = (to: string) => admin.call('GET', `/api/auth/test-emails/mail-${to}`);
        const invite = async (who: string) => {
            await SessionsPage.fill('band-invite-input', who);
            await SessionsPage.scrollTap('band-invite-send-button');
            await SessionsPage.hasTextIn('band-invite-message', who);
        };

        await openBand(band);
        await SessionsPage.scrollTap('band-invite-button');
        await invite(invited.handle);
        expect(await rows('SELECT status FROM band_members WHERE band_id = ? AND user_id = ?', [band, other]))
            .toEqual([{ status: 'invited' }]);
        expect((await emailTo(invited.email)).subject).toContain(text('invites'));

        // Nobody has this address: they get a link to sign up with
        await invite(address);
        const [sent] = await rows('SELECT token, status FROM band_email_invites WHERE band_id = ? AND email = ?', [band, address]);
        expect(sent.status).toBe('pending');
        expect((await emailTo(address)).html).toContain(`/band-invite/${sent.token}`);
    });

    it('should remove a member', async () => {
        const band = await addBand(text('members'), me);
        await withDb(conn => conn.query(
            "INSERT INTO band_members (band_id, user_id, status, invited_by, joined_at) VALUES (?, ?, 'active', ?, NOW())", [band, other, me]));
        await openBand(band);
        await SessionsPage.scrollTap(`remove-member-${other}`);
        await SessionsPage.tap('confirm-button');
        await SessionsPage.waitGone(`band-member-${other}`);
        expect(await rows("SELECT id FROM band_members WHERE band_id = ? AND user_id = ? AND status = 'active'", [band, other])).toEqual([]);
    });

    it('should make a set list, change its songs, rename it and delete it', async () => {
        const band = await addBand(text('setlists'), me);
        const setlist = async () => (await rows('SELECT id, name, songs FROM band_setlists WHERE band_id = ?', [band]))[0];
        const songsAre = (expected: string[]) => browser.waitUntil(
            async () => JSON.stringify(JSON.parse((await setlist()).songs ?? '[]')) === JSON.stringify(expected),
            { timeout: 15000, timeoutMsg: `The songs were never saved as ${expected.join(', ')}` });

        await openBand(band);
        await SessionsPage.scrollTap('new-setlist-button');
        await SessionsPage.fill('setlist-name-input', text('gig'));
        await SessionsPage.tap('setlist-name-confirm-button');
        await SessionsPage.el('setlist-screen').waitForDisplayed({ timeout: 15000 });
        expect((await setlist()).name).toBe(text('gig'));

        const added: string[] = [];
        for (const song of ['First', 'Second', 'Third']) {
            await SessionsPage.fill('add-song-input', song);
            await SessionsPage.scrollTap('add-song-button');
            added.push(song);
            await songsAre(added);
        }
        await SessionsPage.scrollTap('remove-song-2');
        await songsAre(['First', 'Third']);

        // Drag the second song's handle above the first
        const from = await (await SessionsPage.scrollTo('drag-song-2')).getLocation();
        const to = await SessionsPage.el('drag-song-1').getLocation();
        const handle = await SessionsPage.el('drag-song-2');
        await driver.execute('mobile: dragGesture', { elementId: await handle.elementId, endX: from.x + 20, endY: to.y - 20, speed: 800 });
        await songsAre(['Third', 'First']);

        await SessionsPage.scrollTap('rename-setlist-button');
        await SessionsPage.fill('setlist-name-input', text('renamed gig'));
        await SessionsPage.tap('setlist-name-confirm-button');
        await SessionsPage.waitGone('setlist-name-dialog');
        await browser.waitUntil(async () => (await setlist()).name === text('renamed gig'), { timeout: 15000, timeoutMsg: 'The new name was never saved' });

        await SessionsPage.scrollTap('delete-setlist-button');
        await SessionsPage.tap('confirm-button');
        await SessionsPage.waitGone('setlist-screen');
        expect(await setlist()).toBe(undefined);
    });

    it('should set up the band page and publish it', async () => {
        const band = await addBand(text('page'), me);
        const page = async () => (await rows('SELECT band_url, story, is_published FROM band_pages WHERE band_id = ?', [band]))[0];
        await openBand(band);
        await SessionsPage.scrollTap('band-page-button');
        await SessionsPage.fill('band-url-input', `breaktest-${run}`);
        await SessionsPage.fill('band-story-input', 'A band made by a test');
        await SessionsPage.scrollTap('save-settings-button');
        await SessionsPage.scrollTo('settings-saved');
        expect(await page()).toEqual({ band_url: `breaktest-${run}`, story: 'A band made by a test', is_published: 0 });
        await SessionsPage.scrollTap('publish-switch');
        await browser.waitUntil(async () => (await page()).is_published === 1, { timeout: 15000, timeoutMsg: 'The page was never published' });
    });
});
