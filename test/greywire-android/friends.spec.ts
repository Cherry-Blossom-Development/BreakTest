import { signInFresh } from '../../pages/greywire-android/HomePage';
import FriendsPage from '../../pages/greywire-android/FriendsPage';
import { ApiUser, clearFriendship, friendship, userId } from '../../utils/greywireTestData';
import TestUsers from '../data/testUsers';

/**
 * The Friends tab as testmember, with testadmin on the other side through the
 * API (chat.spec.ts uses testuser, so the two can run at once). Each test starts with the two not connected.
 */
describe('Greywire Android - Friends', () => {
    let me: number;
    let other: ApiUser;

    before(async () => {
        me = await userId(TestUsers.member.handle);
        other = await ApiUser.signIn(TestUsers.admin.handle, TestUsers.admin.password);
        // The first Greywire call makes them a Greywire user, so Find lists them
        await other.call('GET', '/api/friends');
        await signInFresh(TestUsers.member.handle, TestUsers.member.password);
    });

    beforeEach(async () => {
        await clearFriendship(me, other.id);
    });

    after(async () => {
        await clearFriendship(me, other.id);
    });

    it('should find a person, send a request and cancel it', async () => {
        await FriendsPage.open('find');
        await FriendsPage.find(other.handle);
        await FriendsPage.tap(`add-friend-${other.id}`);
        await FriendsPage.waitGone(`find-result-${other.id}`);
        expect(await friendship(me, other.id)).toEqual({ user_id: me, friend_id: other.id, status: 'pending' });

        await FriendsPage.tap('friends-section-requests');
        await FriendsPage.tap(`cancel-request-${other.id}`);
        await FriendsPage.confirm();
        await FriendsPage.waitGone(`sent-request-${other.id}`);
        expect(await friendship(me, other.id)).toBe(null);
    });

    it('should say when nobody matches a search', async () => {
        await FriendsPage.open('find');
        await FriendsPage.find('zzqx-nobody');
        expect(await FriendsPage.isShown('find-empty')).toBe(true);
    });

    it('should accept a request and then remove the friend', async () => {
        await other.call('POST', `/api/friends/request/${me}`);
        await FriendsPage.open('requests');
        await FriendsPage.tap(`accept-request-${other.id}`);
        await FriendsPage.waitGone(`friend-request-${other.id}`);
        expect((await friendship(me, other.id))?.status).toBe('accepted');

        await FriendsPage.tap('friends-section-friends');
        await FriendsPage.tap(`remove-friend-${other.id}`);
        await FriendsPage.confirm();
        await FriendsPage.waitGone(`friend-${other.id}`);
        expect(await friendship(me, other.id)).toBe(null);
    });

    it('should decline a request', async () => {
        await other.call('POST', `/api/friends/request/${me}`);
        await FriendsPage.open('requests');
        await FriendsPage.tap(`decline-request-${other.id}`);
        await FriendsPage.waitGone(`friend-request-${other.id}`);
        expect((await friendship(me, other.id))?.status).not.toBe('accepted');

        await FriendsPage.tap('friends-section-friends');
        expect(await FriendsPage.isShown(`friend-${other.id}`, 2000)).toBe(false);
    });

    it('should block a friend from their profile and unblock them', async () => {
        await other.call('POST', `/api/friends/request/${me}`);
        await FriendsPage.open('requests');
        await FriendsPage.tap(`accept-request-${other.id}`);
        await FriendsPage.waitGone(`friend-request-${other.id}`);

        await FriendsPage.tap('friends-section-friends');
        await FriendsPage.tap(`friend-${other.id}`);
        await FriendsPage.el('user-profile-screen').waitForDisplayed({ timeout: 15000 });
        await (await FriendsPage.scrollTo('block-user-button')).click();
        await FriendsPage.confirm();
        expect(await FriendsPage.isShown('blocked-message')).toBe(true);
        expect(await friendship(me, other.id)).toEqual({ user_id: me, friend_id: other.id, status: 'blocked' });
        await FriendsPage.goBack();

        await FriendsPage.open('friends');
        expect(await FriendsPage.isShown(`friend-${other.id}`, 2000)).toBe(false);
        await FriendsPage.tap('friends-section-blocked');
        await FriendsPage.tap(`unblock-${other.id}`);
        await FriendsPage.waitGone(`blocked-${other.id}`);
        expect(await friendship(me, other.id)).toBe(null);
    });
});
