import mysql from 'mysql2/promise';

/**
 * Test data for the Greywire Android specs: direct access to breakroom_test,
 * and API calls as another user (the person on the other side of a friend
 * request or a chat). Everything the specs create starts with TEST_PREFIX, so
 * cleaning up touches nothing else.
 */
export const TEST_PREFIX = 'BreakTest';

// The same backend the app's debug build uses (10.0.2.2:3001 on the emulator)
const API_BASE = (process.env.GREYWIRE_API_URL || 'http://localhost:3001').replace(/\/$/, '');

export async function withDb<T>(fn: (conn: mysql.Connection) => Promise<T>): Promise<T> {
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

/** Runs one query and returns its rows. */
export async function rows(sql: string, params: any[] = []): Promise<any[]> {
    return withDb(async conn => (await conn.query(sql, params))[0] as any[]);
}

export async function userId(handle: string): Promise<number> {
    const [user] = await rows('SELECT id FROM users WHERE handle = ?', [handle]);
    if (!user) throw new Error(`No user ${handle} in the test database`);
    return user.id;
}

/** A signed-in user of the Greywire API, outside the app. */
export class ApiUser {
    private constructor(readonly handle: string, readonly id: number, private readonly cookie: string) {}

    static async signIn(handle: string, password: string): Promise<ApiUser> {
        const res = await fetch(`${API_BASE}/api/auth/login`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json', 'X-Site': 'greywire' },
            body: JSON.stringify({ handle, password }),
        });
        if (res.status !== 200) throw new Error(`API login for ${handle} failed: ${res.status}`);
        const cookie = res.headers.getSetCookie().map(c => c.split(';')[0]).find(c => c.startsWith('jwtToken='));
        if (!cookie) throw new Error(`API login for ${handle} set no jwtToken cookie`);
        return new ApiUser(handle, await userId(handle), cookie);
    }

    /** Calls the API (JSON, or multipart for a FormData) and returns the body; throws unless it succeeds. */
    async call(method: string, path: string, body?: unknown): Promise<any> {
        const form = body instanceof FormData;
        const res = await fetch(`${API_BASE}${path}`, {
            method,
            headers: { ...(form ? {} : { 'Content-Type': 'application/json' }), 'X-Site': 'greywire', Cookie: this.cookie },
            body: body === undefined ? undefined : form ? body : JSON.stringify(body),
        });
        const text = await res.text();
        if (!res.ok) throw new Error(`${method} ${path} as ${this.handle}: ${res.status} ${text}`);
        return text ? JSON.parse(text) : null;
    }
}

/** Removes any friendship, request or block (of either kind) between two users, and the reports blocking makes. */
export async function clearFriendship(a: number, b: number): Promise<void> {
    await withDb(async conn => {
        await conn.query(
            'DELETE FROM friends WHERE (user_id = ? AND friend_id = ?) OR (user_id = ? AND friend_id = ?)', [a, b, b, a]);
        await conn.query(
            'DELETE FROM user_blocks WHERE (blocker_user_id = ? AND blocked_user_id = ?) OR (blocker_user_id = ? AND blocked_user_id = ?)',
            [a, b, b, a]);
        await conn.query(
            `DELETE FROM content_flags WHERE content_type = 'user' AND reason = 'User blocked'
             AND ((flagged_by_user_id = ? AND content_id = ?) OR (flagged_by_user_id = ? AND content_id = ?))`,
            [a, b, b, a]);
    });
}

/** Their friends row as the database has it, or null. */
export async function friendship(a: number, b: number): Promise<{ user_id: number; friend_id: number; status: string } | null> {
    const found = await rows(
        'SELECT user_id, friend_id, status FROM friends WHERE (user_id = ? AND friend_id = ?) OR (user_id = ? AND friend_id = ?)',
        [a, b, b, a]
    );
    return found[0] ?? null;
}

/** Removes the specs' rooms, messages and reports, and DMs between the two users left empty by that. */
export async function clearChat(a: number, b: number): Promise<void> {
    const like = `${TEST_PREFIX}%`;
    await withDb(async conn => {
        await conn.query(
            `DELETE FROM content_flags WHERE content_type = 'chat_message'
             AND content_id IN (SELECT id FROM chat_messages WHERE message LIKE ?)`, [like]);
        await conn.query('DELETE FROM chat_messages WHERE message LIKE ?', [like]);
        await conn.query("DELETE FROM chat_rooms WHERE type = 'room' AND site = 'greywire' AND name LIKE ?", [like]);
        await conn.query(
            `DELETE FROM chat_rooms WHERE type = 'dm' AND name IN (?, ?)
             AND id NOT IN (SELECT room_id FROM chat_messages)`,
            [`dm_${a}_${b}`, `dm_${b}_${a}`]);
    });
}
