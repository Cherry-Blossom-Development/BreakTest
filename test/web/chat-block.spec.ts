import LoginPage from '../../pages/web/LoginPage';
import ChatPage from '../../pages/web/ChatPage';
import TestUsers from '../data/testUsers';
import { ApiUser, clearFriendship, rows, userId, withDb } from '../../utils/greywireTestData';

/**
 * Blocking someone hides their messages in shared rooms (backend
 * utilities/blocks.js). testuser in the browser, testadmin through the API
 * (GREYWIRE_API_URL, http://localhost:3001 by default), so this needs the
 * local Docker test environment.
 */
(process.env.TEST_ENV === 'local' ? describe : describe.skip)('Breakroom Web - Blocking in chat', () => {
    const run = Date.now().toString(36);
    // Not TEST_PREFIX: the Android specs' clean-up deletes those, and may run at the same time
    const text = (name: string) => `WebBlock ${name} ${run}`;
    const message = (name: string) => $(`//div[contains(@class, "message-content")][contains(., "${text(name)}")]`);
    let me: number;
    let other: ApiUser;
    let general: number;
    const post = (name: string) => other.call('POST', `/api/chat/rooms/${general}/messages`, { message: text(name) });

    before(async () => {
        me = await userId(TestUsers.standard.handle);
        other = await ApiUser.signIn(TestUsers.admin.handle, TestUsers.admin.password);
        await clearFriendship(me, other.id);
        const [room] = await rows("SELECT id FROM chat_rooms WHERE site = 'prosaurus' AND name = 'General'");
        general = room.id;
        await post('before block');
        await LoginPage.open();
        await LoginPage.login(TestUsers.standard.handle, TestUsers.standard.password);
        await browser.waitUntil(async () => !(await browser.getUrl()).includes('/login'), { timeout: 15000 });
        await browser.url('/chat');
        await $('.room-item').waitForExist({ timeout: 15000 });
        await ChatPage.selectRoom('General');
    });

    after(async () => {
        await withDb(conn => conn.query("DELETE FROM chat_messages WHERE message LIKE 'WebBlock %'"));
        await clearFriendship(me, other.id);
    });

    it('should remove their messages from the room at once', async () => {
        await message('before block').waitForExist({ timeout: 15000 });
        const row = message('before block').$('./ancestor::div[contains(concat(" ", @class, " "), " message ")]');
        await row.$('.msg-menu-btn').click();
        await row.$('button=Block User').click();
        await message('before block').waitForExist({ timeout: 15000, reverse: true });
    });

    it('should not show what they send while blocked', async () => {
        await post('while blocked');
        // Our own message comes after it, so once this shows theirs would have too
        await ChatPage.messageInput.setValue(text('mine'));
        await browser.keys('Enter');
        await message('mine').waitForExist({ timeout: 15000 });
        expect(await message('while blocked').isExisting()).toBe(false);
    });

    it('should list them as blocked on Friends, and show their messages after unblocking', async () => {
        await browser.url('/friends');
        await $('button*=Blocked').click();
        const card = $(`//div[contains(@class, "user-card")][contains(., "${other.handle}")]`);
        await card.waitForExist({ timeout: 15000 });
        await card.$('button=Unblock').click();
        await card.waitForExist({ timeout: 15000, reverse: true });

        await browser.url('/chat');
        await $('.room-item').waitForExist({ timeout: 15000 });
        await ChatPage.selectRoom('General');
        await message('while blocked').waitForExist({ timeout: 15000 });
        expect(await message('before block').isExisting()).toBe(true);
    });
});
