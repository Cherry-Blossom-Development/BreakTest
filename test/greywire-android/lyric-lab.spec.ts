import { signInFresh } from '../../pages/greywire-android/HomePage';
import LyricLab from '../../pages/greywire-android/LyricLabPage';
import { ApiUser, TEST_PREFIX, rows, userId, withDb } from '../../utils/greywireTestData';
import TestUsers from '../data/testUsers';

/**
 * Lyric Lab as testmember, with testadmin as the collaborator through the API.
 * Songs and lyrics start with "BreakTest" and are removed before and after.
 */
describe('Greywire Android - Lyric Lab', () => {
    let me: number;
    let other: ApiUser;
    const run = Date.now().toString(36);
    const text = (name: string) => `${TEST_PREFIX} ${name} ${run}`;

    async function clear(): Promise<void> {
        await withDb(async conn => {
            await conn.query('DELETE FROM lyrics WHERE user_id IN (?) AND content LIKE ?', [[me, other.id], `${TEST_PREFIX}%`]);
            await conn.query('DELETE FROM songs WHERE user_id IN (?) AND title LIKE ?', [[me, other.id], `${TEST_PREFIX}%`]);
        });
    }

    const songByTitle = async (title: string) => (await rows('SELECT * FROM songs WHERE title = ?', [title]))[0];
    const lyricByContent = async (content: string) => (await rows('SELECT * FROM lyrics WHERE content = ?', [content]))[0];

    /** A song of testmember's, made straight in the database. */
    async function addSong(title: string): Promise<number> {
        return withDb(async conn => {
            const [made]: any = await conn.query('INSERT INTO songs (user_id, title) VALUES (?, ?)', [me, title]);
            return made.insertId;
        });
    }

    before(async () => {
        me = await userId(TestUsers.member.handle);
        other = await ApiUser.signIn(TestUsers.admin.handle, TestUsers.admin.password);
        await clear();
        await signInFresh(TestUsers.member.handle, TestUsers.member.password);
    });

    after(clear);

    it('should save a quick idea and promote it to a song', async () => {
        await LyricLab.open('ideas');
        await LyricLab.add('quick-idea-item');
        await LyricLab.fill('idea-content-input', text('idea'));
        await LyricLab.fill('idea-mood-input', 'Calm');
        await LyricLab.scrollTap('idea-save-button');
        await LyricLab.waitGone('quick-idea-screen');
        const idea = await lyricByContent(text('idea'));
        expect(idea.mood).toBe('Calm');
        expect(idea.song_id).toBe(null);

        await LyricLab.tap('lyric-lab-section-ideas');
        await LyricLab.scrollTap(`idea-${idea.id}`);
        await LyricLab.scrollTap('promote-idea-button');
        await LyricLab.el('promote-song-screen').waitForDisplayed({ timeout: 15000 });
        await LyricLab.fill('song-title-input', text('promoted'));
        await LyricLab.scrollTap('song-save-button');
        await LyricLab.el('song-detail-screen').waitForDisplayed({ timeout: 15000 });
        await LyricLab.scrollTo(`lyric-${idea.id}`);
        const song = await songByTitle(text('promoted'));
        expect(song.status).toBe('writing');
        expect((await lyricByContent(text('idea'))).song_id).toBe(song.id);
    });

    it('should create a song and add, edit and delete a lyric', async () => {
        await LyricLab.open('songs');
        await LyricLab.add('new-song-item');
        await LyricLab.fill('song-title-input', text('song'));
        await LyricLab.fill('song-genre-input', 'Blues');
        await LyricLab.pick('song-status-picker', 'Complete');
        await LyricLab.scrollTap('song-save-button');
        await LyricLab.waitGone('new-song-screen');
        const song = await songByTitle(text('song'));
        expect(song.genre).toBe('Blues');
        expect(song.status).toBe('complete');

        if (!(await LyricLab.isShown('song-detail-screen', 2000))) await LyricLab.scrollTap(`song-${song.id}`);
        await LyricLab.scrollTap('add-lyric-button');
        await LyricLab.fill('lyric-content-input', text('verse'));
        await LyricLab.pick('lyric-section-picker', 'Chorus');
        await LyricLab.scrollTap('lyric-save-button');
        await LyricLab.waitGone('add-lyric-screen');
        const lyric = await lyricByContent(text('verse'));
        expect(lyric.section_type).toBe('chorus');
        expect(lyric.song_id).toBe(song.id);

        await LyricLab.scrollTap(`lyric-${lyric.id}`);
        await LyricLab.fill('lyric-content-input', text('rewritten'));
        await LyricLab.scrollTap('lyric-save-button');
        await LyricLab.waitGone('edit-lyric-screen');
        expect((await lyricByContent(text('rewritten'))).id).toBe(lyric.id);

        await LyricLab.scrollTap(`lyric-${lyric.id}`);
        await LyricLab.scrollTap('delete-lyric-button');
        await LyricLab.tap('confirm-button');
        await LyricLab.waitGone('edit-lyric-screen');
        await LyricLab.waitGone(`lyric-${lyric.id}`);
        expect(await lyricByContent(text('rewritten'))).toBe(undefined);
    });

    it('should add a collaborator and remove them', async () => {
        const songId = await addSong(text('shared'));
        const role = async () => (await rows('SELECT role FROM song_collaborators WHERE song_id = ? AND user_id = ?', [songId, other.id]))[0]?.role;
        await LyricLab.open('songs');
        await LyricLab.scrollTap(`song-${songId}`);
        await LyricLab.fill('collaborator-handle-input', other.handle);
        await LyricLab.scrollTap('collaborator-role-editor');
        await LyricLab.scrollTap('add-collaborator-button');
        await LyricLab.scrollTo(`collaborator-${other.id}`);
        expect(await role()).toBe('editor');

        await LyricLab.scrollTap(`remove-collaborator-${other.id}`);
        await LyricLab.tap('confirm-button');
        await LyricLab.waitGone(`collaborator-${other.id}`);
        expect(await role()).toBe(undefined);
    });

    it("should give a deleted song's lyrics back as ideas", async () => {
        const songId = await addSong(text('doomed'));
        await withDb(conn => conn.query(
            "INSERT INTO lyrics (user_id, song_id, content, section_type) VALUES (?, ?, ?, 'verse')", [me, songId, text('kept')]));
        await LyricLab.open('songs');
        await LyricLab.scrollTap(`song-${songId}`);
        await LyricLab.tap('edit-song-button');
        await LyricLab.scrollTap('delete-song-button');
        await LyricLab.tap('confirm-button');
        await LyricLab.el('lyric-lab-screen').waitForDisplayed({ timeout: 15000 });
        expect(await songByTitle(text('doomed'))).toBe(undefined);
        const kept = await lyricByContent(text('kept'));
        expect(kept.song_id).toBe(null);
        await LyricLab.tap('lyric-lab-section-ideas');
        await LyricLab.scrollTo(`idea-${kept.id}`);
    });

    it('should show a song shared with me as a viewer, without editing', async () => {
        const songId = await withDb(async conn => {
            const [made]: any = await conn.query(
                "INSERT INTO songs (user_id, title, visibility) VALUES (?, ?, 'collaborators')", [other.id, text('theirs')]);
            await conn.query(
                "INSERT INTO song_collaborators (song_id, user_id, role, invited_by) VALUES (?, ?, 'viewer', ?)", [made.insertId, me, other.id]);
            return made.insertId as number;
        });
        await LyricLab.open('songs');
        await LyricLab.scrollTap(`song-${songId}`);
        await LyricLab.el('song-header').waitForDisplayed({ timeout: 15000 });
        expect(await LyricLab.isShown('edit-song-button', 1500)).toBe(false);
        expect(await LyricLab.isShown('add-lyric-button', 1500)).toBe(false);
    });
});
