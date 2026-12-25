import { signInFresh } from '../../pages/greywire-android/HomePage';
import ChatPage from '../../pages/greywire-android/ChatPage';
import FriendsPage from '../../pages/greywire-android/FriendsPage';
import { ApiUser, TEST_PREFIX, clearChat, clearFriendship, rows, userId, withDb } from '../../utils/greywireTestData';
import TestUsers from '../data/testUsers';

/**
 * The Chat tab as testmember, with testuser on the other side through the API.
 * Messages and rooms start with "BreakTest" and are removed before and after.
 */
describe('Greywire Android - Chat', () => {
    let me: number;
    let other: ApiUser;
    let general: number;
    const run = Date.now().toString(36);
    const text = (name: string) => `${TEST_PREFIX} ${name} ${run}`;

    /** The id of the message with this text, once it's saved. */
    async function messageId(message: string): Promise<number> {
        let id = 0;
        await browser.waitUntil(async () => {
            const [found] = await rows('SELECT id FROM chat_messages WHERE message = ?', [message]);
            id = found?.id ?? 0;
            return id > 0;
        }, { timeout: 15000, timeoutMsg: `The message "${message}" was never saved` });
        return id;
    }

    before(async () => {
        me = await userId(TestUsers.member.handle);
        other = await ApiUser.signIn(TestUsers.standard.handle, TestUsers.standard.password);
        await other.call('GET', '/api/chat/rooms'); // joins the Greywire default rooms
        await clearChat(me, other.id);
        await clearFriendship(me, other.id);
        const [room] = await rows("SELECT id FROM chat_rooms WHERE site = 'greywire' AND name = 'General'");
        general = room.id;
        await signInFresh(TestUsers.member.handle, TestUsers.member.password);
    });

    after(async () => {
        await clearChat(me, other.id);
        await clearFriendship(me, other.id);
    });

    describe('messages in a room', () => {
        before(async () => {
            await ChatPage.openRoom(general);
        });

        it('should send, edit and delete a message', async () => {
            await ChatPage.send(text('sent'));
            expect(await ChatPage.hasText(text('sent'))).toBe(true);
            const id = await messageId(text('sent'));
            await ChatPage.hideKeyboard();

            await ChatPage.messageAction(id, 'edit');
            await ChatPage.fill('edit-message-input', text('edited'));
            await ChatPage.tap('edit-message-save-button');
            await ChatPage.waitGone('edit-message-dialog');
            expect(await ChatPage.hasText(text('edited'))).toBe(true);
            expect(await messageId(text('edited'))).toBe(id);

            await ChatPage.messageAction(id, 'delete');
            await ChatPage.tap('confirm-button');
            await ChatPage.waitGone(`message-${id}`);
            // The backend hides a deleted message rather than removing it
            expect(await rows('SELECT is_hidden FROM chat_messages WHERE id = ?', [id])).toEqual([{ is_hidden: 1 }]);
        });

        it('should show a new message from someone else straight away, and report it', async () => {
            await other.call('POST', `/api/chat/rooms/${general}/messages`, { message: text('live') });
            expect(await ChatPage.hasText(text('live'))).toBe(true);

            const id = await messageId(text('live'));
            await ChatPage.messageAction(id, 'report');
            await ChatPage.tap('flag-submit-button');
            expect(await ChatPage.isShown('chat-notice')).toBe(true);
            await ChatPage.waitGone(`message-${id}`);
            const flags = await rows(
                "SELECT flagged_by_user_id FROM content_flags WHERE content_type = 'chat_message' AND content_id = ?", [id]);
            expect(flags).toEqual([{ flagged_by_user_id: me }]);
        });
    });

    it("should hide a blocked person's messages in a room until they're unblocked", async () => {
        const post = (message: string) => other.call('POST', `/api/chat/rooms/${general}/messages`, { message });
        const admin = await ApiUser.signIn(TestUsers.admin.handle, TestUsers.admin.password);
        await post(text('before block'));
        await ChatPage.openRoom(general);
        expect(await ChatPage.hasText(text('before block'))).toBe(true);
        await ChatPage.leaveScreen();

        // The web's kind of block, which the app's Blocked list shows too
        const myself = await ApiUser.signIn(TestUsers.member.handle, TestUsers.member.password);
        await myself.call('POST', `/api/moderation/block/${other.id}`);
        await ChatPage.openRoom(general);
        await post(text('while blocked'));
        // Sent after it by someone else, so once this shows the blocked one would have too
        await admin.call('POST', `/api/chat/rooms/${general}/messages`, { message: text('from admin') });
        expect(await ChatPage.hasText(text('from admin'))).toBe(true);
        expect(await ChatPage.isShown(`message-${await messageId(text('while blocked'))}`, 1000)).toBe(false);
        expect(await ChatPage.isShown(`message-${await messageId(text('before block'))}`, 1000)).toBe(false);
        await ChatPage.leaveScreen();

        await FriendsPage.open('blocked');
        await FriendsPage.tap(`unblock-${other.id}`);
        await FriendsPage.waitGone(`blocked-${other.id}`);
        await ChatPage.openRoom(general);
        expect(await ChatPage.hasText(text('while blocked'))).toBe(true);
        await ChatPage.leaveScreen();
    });

    it('should show a direct message and answer it', async () => {
        await other.call('POST', '/api/chat/dm', { userId: me });
        const [dm] = await rows(
            "SELECT id FROM chat_rooms WHERE type = 'dm' AND name IN (?, ?)", [`dm_${other.id}_${me}`, `dm_${me}_${other.id}`]);
        await other.call('POST', `/api/chat/rooms/${dm.id}/messages`, { message: text('question') });

        await ChatPage.open('messages');
        await ChatPage.tap(`chat-dm-${dm.id}`);
        expect(await ChatPage.hasText(text('question'))).toBe(true);
        await ChatPage.send(text('answer'));
        await messageId(text('answer'));
        const { messages } = await other.call('GET', `/api/chat/rooms/${dm.id}/messages`);
        expect(messages.map((m: any) => m.message)).toContain(text('answer'));

        // A photo without text gets a preview in the list
        const photo = await withDb(async conn => (await conn.query(
            "INSERT INTO chat_messages (room_id, user_id, message, image_path, created_at) VALUES (?, ?, NULL, 'chat/breaktest.jpg', NOW() + INTERVAL 1 SECOND)",
            [dm.id, other.id]) as any)[0].insertId);
        try {
            await ChatPage.goBack();
            await ChatPage.waitGone('chat-room-screen');
            expect(await ChatPage.hasText('sent an image')).toBe(true);
        } finally {
            await withDb(conn => conn.query('DELETE FROM chat_messages WHERE id = ?', [photo]));
        }
    });

    it('should create a room, invite someone and delete it', async () => {
        const name = text('room');
        await ChatPage.open('rooms');
        await (await ChatPage.scrollTo('create-room-button')).click();
        await ChatPage.el('room-name-input').waitForDisplayed({ timeout: 15000 });
        await ChatPage.el('room-name-input').setValue(name);
        await ChatPage.el('room-description-input').setValue('Made by a test');
        await ChatPage.hideKeyboard();
        await ChatPage.tap('room-form-save-button');
        await ChatPage.roomScreen.waitForDisplayed({ timeout: 15000 });
        const [room] = await rows('SELECT id, owner_id, site FROM chat_rooms WHERE name = ?', [name]);
        expect(room).toEqual({ id: room.id, owner_id: me, site: 'greywire' });

        await ChatPage.tap('room-menu-button');
        await ChatPage.tap('invite-to-room-item');
        await ChatPage.el('room-invite-input').waitForDisplayed({ timeout: 15000 });
        await ChatPage.el('room-invite-input').setValue(other.handle);
        await ChatPage.hideKeyboard();
        await ChatPage.tap(`room-invite-send-${other.id}`);
        expect(await ChatPage.isShown('room-invite-message')).toBe(true);
        expect(await rows('SELECT accepted FROM users_rooms WHERE room_id = ? AND user_id = ?', [room.id, other.id]))
            .toEqual([{ accepted: 0 }]);
        await ChatPage.tap('room-invite-done-button');

        await ChatPage.tap('room-menu-button');
        await ChatPage.tap('delete-room-item');
        await ChatPage.tap('confirm-button');
        await ChatPage.waitGone('chat-room-screen');
        expect(await ChatPage.isShown(`chat-room-${room.id}`, 2000)).toBe(false);
    });

    it('should accept a room invite and leave the room', async () => {
        // testuser isn't a member, so can't create a room through the API
        const roomId = await withDb(async conn => {
            const [made]: any = await conn.query(
                "INSERT INTO chat_rooms (name, description, owner_id, site) VALUES (?, 'Made by a test', ?, 'greywire')",
                [text('invite'), other.id]);
            await conn.query('INSERT INTO users_rooms (user_id, room_id, accepted) VALUES (?, ?, true)', [other.id, made.insertId]);
            return made.insertId as number;
        });
        await other.call('POST', `/api/chat/rooms/${roomId}/invite`, { userId: me });

        await ChatPage.open('rooms');
        await ChatPage.tap(`accept-room-invite-${roomId}`);
        await ChatPage.roomScreen.waitForDisplayed({ timeout: 15000 });
        await ChatPage.tap('room-menu-button');
        await ChatPage.tap('leave-room-item');
        await ChatPage.tap('confirm-button');
        await ChatPage.waitGone('chat-room-screen');
        expect(await rows('SELECT accepted FROM users_rooms WHERE room_id = ? AND user_id = ?', [roomId, me])).toEqual([]);
    });
});
