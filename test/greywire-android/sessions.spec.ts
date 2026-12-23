import fs from 'fs';
import path from 'path';
import { signInFresh } from '../../pages/greywire-android/HomePage';
import { GREYWIRE_APP_ID } from '../../pages/greywire-android/GreywirePage';
import SessionsPage from '../../pages/greywire-android/SessionsPage';
import { ApiUser, TEST_PREFIX, rows } from '../../utils/greywireTestData';
import TestUsers from '../data/testUsers';

const RECORDING = path.resolve(__dirname, '..', 'data', 'fixtures', 'test-recording.wav');

/**
 * Sessions as testmember (members have no upload limit). Recordings start with
 * "BreakTest" and are deleted through the API, which also removes their files.
 */
describe('Greywire Android - Sessions', () => {
    let me: ApiUser;
    let sessionId: number;
    const run = Date.now().toString(36);
    const text = (name: string) => `${TEST_PREFIX} ${name} ${run}`;

    const session = async (id: number) => (await rows('SELECT * FROM sessions WHERE id = ?', [id]))[0];

    async function clear(): Promise<void> {
        const left = await rows('SELECT id FROM sessions WHERE user_id = ? AND name LIKE ?', [me.id, `${TEST_PREFIX}%`]);
        for (const { id } of left) await me.call('DELETE', `/api/sessions/${id}`);
    }

    before(async () => {
        me = await ApiUser.signIn(TestUsers.member.handle, TestUsers.member.password);
        await clear();
        const form = new FormData();
        form.append('audio', new Blob([fs.readFileSync(RECORDING)], { type: 'audio/wav' }), 'test-recording.wav');
        form.append('name', text('take'));
        form.append('session_type', 'individual');
        sessionId = (await me.call('POST', '/api/sessions', form)).session.id;
        await signInFresh(TestUsers.member.handle, TestUsers.member.password);
        await SessionsPage.open('mine');
        await SessionsPage.scrollTap(`session-${sessionId}`);
        await SessionsPage.el('session-detail-screen').waitForDisplayed({ timeout: 15000 });
    });

    after(async () => {
        await clear();
    });

    it('should play a recording', async () => {
        await SessionsPage.scrollTap('play-button');
        // "0:01 / 0:01": the total length shows once the player has loaded the clip
        await $('android=new UiSelector().textContains(" / 0:0")').waitForDisplayed({ timeout: 20000 });
        expect(await SessionsPage.isShown('player-error', 1000)).toBe(false);
    });

    it('should rate a recording and clear the rating', async () => {
        const rating = async () => (await rows('SELECT rating FROM session_ratings WHERE session_id = ? AND user_id = ?', [sessionId, me.id]))[0]?.rating;
        await SessionsPage.scrollTap('rate-8');
        await browser.waitUntil(async () => (await rating()) === 8, { timeout: 15000, timeoutMsg: 'The rating was never saved' });
        await SessionsPage.scrollTap('rate-8');
        await browser.waitUntil(async () => (await rating()) === undefined, { timeout: 15000, timeoutMsg: 'The rating was never cleared' });
    });

    it('should add a comment, reply to it and delete the reply', async () => {
        const comment = async (content: string) => {
            let found: any;
            await browser.waitUntil(async () => {
                [found] = await rows('SELECT id, parent_id FROM session_comments WHERE session_id = ? AND content = ?', [sessionId, content]);
                return found !== undefined;
            }, { timeout: 15000, timeoutMsg: `The comment "${content}" was never saved` });
            return found;
        };
        await SessionsPage.fill('comment-input', text('comment'));
        await SessionsPage.scrollTap('post-comment-button');
        const first = await comment(text('comment'));
        await SessionsPage.scrollTap(`reply-comment-${first.id}`);
        await SessionsPage.fill('reply-input', text('reply'));
        await SessionsPage.scrollTap('post-reply-button');
        const reply = await comment(text('reply'));
        expect(reply.parent_id).toBe(first.id);

        await SessionsPage.scrollTap(`delete-comment-${reply.id}`);
        await SessionsPage.tap('confirm-button');
        await SessionsPage.waitGone(`comment-${reply.id}`);
        await SessionsPage.scrollTo(`comment-${first.id}`);
    });

    it('should edit the name and instrument', async () => {
        await SessionsPage.scrollTap('edit-session-button');
        await SessionsPage.fill('edit-session-name-input', text('renamed'));
        await SessionsPage.pick('edit-session-instrument-picker', 'Banjo');
        await SessionsPage.scrollTap('edit-session-save-button');
        await SessionsPage.waitGone('session-edit-screen');
        const saved = await session(sessionId);
        expect(saved.name).toBe(text('renamed'));
        const [banjo] = await rows("SELECT id FROM instruments WHERE name = 'Banjo'");
        expect(saved.instrument_id).toBe(banjo.id);
    });

    it('should delete a recording', async () => {
        await SessionsPage.scrollTap('delete-session-button');
        await SessionsPage.tap('confirm-button');
        await SessionsPage.waitGone('session-detail-screen');
        await SessionsPage.waitGone(`session-${sessionId}`);
        expect(await session(sessionId)).toBe(undefined);
    });

    it('should record in the app and upload it', async () => {
        // Clearing the app's data at the start took the permission away
        await driver.execute('mobile: changePermissions', {
            action: 'grant', appPackage: GREYWIRE_APP_ID, permissions: 'android.permission.RECORD_AUDIO',
        });
        await SessionsPage.open('mine');
        await SessionsPage.scrollTap('upload-button');
        await SessionsPage.scrollTap('record-button');
        await SessionsPage.el('recording-panel').waitForDisplayed({ timeout: 15000 });
        await driver.pause(3000);
        await SessionsPage.scrollTap('stop-recording-button');
        await SessionsPage.el('recorded-file').waitForDisplayed({ timeout: 15000 });
        await SessionsPage.scrollTap('upload-type-individual');
        await SessionsPage.fill('session-name-input', text('recorded'));
        await SessionsPage.scrollTap('upload-submit-button');
        // The server transcodes before it answers
        await SessionsPage.waitGone('upload-screen', 60000);
        const [made] = await rows('SELECT session_type, site, duration_ms FROM sessions WHERE name = ?', [text('recorded')]);
        expect(made.session_type).toBe('individual');
        expect(made.site).toBe('greywire');
        expect(made.duration_ms).toBeGreaterThan(1000);
    });
});
