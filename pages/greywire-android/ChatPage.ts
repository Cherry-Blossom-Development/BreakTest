import GreywirePage from './GreywirePage';
import TabsPage from './TabsPage';

/** The Chat tab: the lists of rooms and direct messages, and an open room. */
class GreywireChatPage extends GreywirePage {
    get roomScreen() { return this.rid('chat-room-screen'); }
    get messageInput() { return this.rid('message-input'); }

    /** Opens the tab afresh on one of its lists, leaving any open room. */
    async open(section: 'rooms' | 'messages'): Promise<void> {
        if (await this.roomScreen.isDisplayed()) await this.leaveScreen();
        await TabsPage.open('home');
        await TabsPage.open('chat');
        await this.tap(`chat-section-${section}`);
    }

    /** Back from a room to the lists. */
    async leaveScreen(): Promise<void> {
        await this.hideKeyboard();
        await this.tap('back-button');
        await this.waitGone('chat-room-screen');
    }

    async openRoom(roomId: number): Promise<void> {
        await this.open('rooms');
        await (await this.scrollTo(`chat-room-${roomId}`)).click();
        await this.roomScreen.waitForDisplayed({ timeout: 15000 });
    }

    async send(text: string): Promise<void> {
        await this.messageInput.waitForDisplayed({ timeout: 15000 });
        await this.messageInput.setValue(text);
        await this.tap('send-message-button');
    }

    /** Long-presses a message and picks an item from its menu. */
    async messageAction(messageId: number, item: 'edit' | 'delete' | 'report'): Promise<void> {
        const message = this.rid(`message-${messageId}`);
        await message.waitForDisplayed({ timeout: 15000 });
        await driver.execute('mobile: longClickGesture', { elementId: await message.elementId, duration: 800 });
        await this.tap(`${item}-message-item`);
    }
}

export default new GreywireChatPage();
