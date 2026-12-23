import { signInFresh } from '../../pages/greywire-android/HomePage';
import ProfilePage from '../../pages/greywire-android/ProfilePage';
import { TEST_PREFIX, rows, userId, withDb } from '../../utils/greywireTestData';
import TestUsers from '../data/testUsers';

const INSTRUMENT = 'Banjo';

/**
 * The Profile tab and Settings as testuser. The names, bios and settings are
 * put back afterwards, and the instrument and band the tests add are removed.
 */
describe('Greywire Android - Profile', () => {
    let me: number;
    let user: any;
    let musician: any;
    let settings: any;

    async function removeAdded(): Promise<void> {
        await withDb(async conn => {
            await conn.query(
                'DELETE FROM user_instruments WHERE user_id = ? AND instrument_id = (SELECT id FROM instruments WHERE name = ?)',
                [me, INSTRUMENT]);
            await conn.query('DELETE FROM user_band_history WHERE user_id = ? AND band_name LIKE ?', [me, `${TEST_PREFIX}%`]);
        });
    }

    before(async () => {
        me = await userId(TestUsers.standard.handle);
        [user] = await rows('SELECT first_name, last_name, bio FROM users WHERE id = ?', [me]);
        [musician] = await rows('SELECT bio, musician_only FROM musician_profiles WHERE user_id = ?', [me]);
        [settings] = await rows(
            `SELECT notifications_enabled, notify_chat_messages, notify_friend_requests, notify_blog_comments
             FROM user_settings WHERE user_id = ?`, [me]);
        await removeAdded();
        await signInFresh(TestUsers.standard.handle, TestUsers.standard.password);
    });

    beforeEach(async () => {
        await ProfilePage.open();
    });

    after(async () => {
        await removeAdded();
        await withDb(async conn => {
            await conn.query('UPDATE users SET ? WHERE id = ?', [user, me]);
            if (musician) await conn.query('UPDATE musician_profiles SET ? WHERE user_id = ?', [musician, me]);
            else await conn.query('DELETE FROM musician_profiles WHERE user_id = ?', [me]);
            if (settings) await conn.query('UPDATE user_settings SET ? WHERE user_id = ?', [settings, me]);
            else await conn.query('DELETE FROM user_settings WHERE user_id = ?', [me]);
        });
    });

    it('should show the name and handle', async () => {
        expect(await ProfilePage.el('profile-name').getText()).toBe(`${user.first_name} ${user.last_name}`);
        expect(await ProfilePage.el('profile-handle').getText()).toBe(`@${TestUsers.standard.handle}`);
    });

    it('should edit the name and bio', async () => {
        await ProfilePage.scrollTap('edit-profile-button');
        await ProfilePage.fill('edit-first-name-input', 'Edited');
        await ProfilePage.fill('edit-last-name-input', 'Name');
        await ProfilePage.fill('edit-bio-input', `${TEST_PREFIX} bio`);
        await ProfilePage.scrollTap('profile-save-button');
        await ProfilePage.waitForReturn('profile-edit-screen');
        await ProfilePage.scrollTo('profile-header');
        expect(await ProfilePage.el('profile-name').getText()).toBe('Edited Name');
        const [saved] = await rows('SELECT first_name, last_name, bio FROM users WHERE id = ?', [me]);
        expect(saved.first_name).toBe('Edited');
        expect(saved.last_name).toBe('Name');
        expect(saved.bio).toContain(`${TEST_PREFIX} bio`);
    });

    it('should ask before discarding unsaved changes', async () => {
        await ProfilePage.scrollTap('edit-profile-button');
        await ProfilePage.fill('edit-first-name-input', 'Unsaved');
        await ProfilePage.goBack();
        await ProfilePage.el('confirm-button').waitForDisplayed({ timeout: 10000 });
        await $('android=new UiSelector().text("Keep editing")').click();
        await ProfilePage.waitGone('confirm-button');
        expect(await ProfilePage.el('edit-first-name-input').getText()).toBe('Unsaved');

        await ProfilePage.goBack();
        await ProfilePage.tap('confirm-button');
        await ProfilePage.waitForReturn('profile-edit-screen');
        expect(await rows('SELECT id FROM users WHERE id = ? AND first_name = ?', [me, 'Unsaved'])).toEqual([]);

        // Nothing changed: Back leaves without asking
        await ProfilePage.scrollTap('edit-music-bio-button');
        await ProfilePage.scrollTo('music-bio-input');
        await ProfilePage.goBack();
        await ProfilePage.waitForReturn('music-bio-screen');
    });

    it('should edit the music bio and show only the Musician Profile', async () => {
        await ProfilePage.scrollTap('edit-music-bio-button');
        await ProfilePage.fill('music-bio-input', `${TEST_PREFIX} music bio`);
        await ProfilePage.scrollTap('music-bio-save-button');
        await ProfilePage.waitForReturn('music-bio-screen');

        const before = await ProfilePage.isOn('musician-only-switch');
        await ProfilePage.scrollTap('musician-only-switch');
        await browser.waitUntil(async () => {
            const [saved] = await rows('SELECT bio, musician_only FROM musician_profiles WHERE user_id = ?', [me]);
            return saved.bio.includes(`${TEST_PREFIX} music bio`) && Boolean(saved.musician_only) === !before;
        }, { timeout: 15000, timeoutMsg: 'The music bio and the switch were never both saved' });
    });

    it('should add an instrument, edit it and remove it', async () => {
        const saved = async () => (await rows(
            `SELECT ui.id, ui.skill_level, ui.years_playing FROM user_instruments ui
             JOIN instruments i ON i.id = ui.instrument_id WHERE ui.user_id = ? AND i.name = ?`, [me, INSTRUMENT]))[0];

        await ProfilePage.scrollTap('add-instrument-button');
        await ProfilePage.pick('instrument-choice-picker', INSTRUMENT);
        await ProfilePage.pick('skill-level-picker', 'Advanced');
        await ProfilePage.fill('years-playing-input', '7');
        await ProfilePage.scrollTap('instrument-save-button');
        await ProfilePage.waitForReturn('instrument-edit-screen');
        const added = await saved();
        expect(added).toEqual({ id: added.id, skill_level: 'advanced', years_playing: 7 });

        await ProfilePage.scrollTap(`profile-instrument-${added.id}`);
        await ProfilePage.fill('years-playing-input', '8');
        await ProfilePage.scrollTap('instrument-save-button');
        await ProfilePage.waitForReturn('instrument-edit-screen');
        expect((await saved()).years_playing).toBe(8);

        await ProfilePage.scrollTap(`profile-instrument-${added.id}`);
        await ProfilePage.scrollTap('remove-instrument-button');
        await ProfilePage.tap('confirm-button');
        await ProfilePage.waitForReturn('instrument-edit-screen');
        expect(await saved()).toBe(undefined);
    });

    it('should add a band to the profile and remove it', async () => {
        const name = `${TEST_PREFIX} Band`;
        const saved = async () => (await rows(
            'SELECT id, role, start_year, is_current FROM user_band_history WHERE user_id = ? AND band_name = ?', [me, name]))[0];

        await ProfilePage.scrollTap('add-band-button');
        await ProfilePage.fill('band-name-input', name);
        await ProfilePage.fill('band-role-input', 'Guitar');
        await ProfilePage.fill('band-start-year-input', '2019');
        if (!(await ProfilePage.isOn('band-current-switch'))) await ProfilePage.scrollTap('band-current-switch');
        await ProfilePage.scrollTap('band-save-button');
        await ProfilePage.waitForReturn('band-edit-screen');
        const added = await saved();
        expect(added).toEqual({ id: added.id, role: 'Guitar', start_year: 2019, is_current: 1 });

        await ProfilePage.scrollTap(`profile-band-${added.id}`);
        await ProfilePage.scrollTap('remove-band-button');
        await ProfilePage.tap('confirm-button');
        await ProfilePage.waitForReturn('band-edit-screen');
        expect(await saved()).toBe(undefined);
    });

    it('should save a notification setting as it changes', async () => {
        await ProfilePage.scrollTap('settings-button');
        await ProfilePage.el('settings-screen').waitForDisplayed({ timeout: 15000 });
        const before = await ProfilePage.isOn('notify-friend-requests-switch');
        await ProfilePage.scrollTap('notify-friend-requests-switch');
        await browser.waitUntil(async () => {
            const [saved] = await rows('SELECT notify_friend_requests AS value FROM user_settings WHERE user_id = ?', [me]);
            return saved !== undefined && Boolean(saved.value) === !before;
        }, { timeout: 15000, timeoutMsg: 'The setting was never saved' });
        expect(await ProfilePage.isOn('notify-friend-requests-switch')).toBe(!before);
        await ProfilePage.goBack();
    });
});
