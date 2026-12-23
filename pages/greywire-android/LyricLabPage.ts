import GreywirePage from './GreywirePage';
import TabsPage from './TabsPage';

/** Lyric Lab, inside the Sessions tab: the lists, the forms and a song. */
class GreywireLyricLabPage extends GreywirePage {
    /** Opens Lyric Lab from My Sessions on one of its lists. */
    async open(section: 'songs' | 'ideas'): Promise<void> {
        for (let i = 0; i < 4 && !(await this.rid('sessions-screen').isDisplayed()); i++) {
            if (await this.rid('home-title').isDisplayed()) await this.rid('tab-sessions').click();
            else await this.goBack();
            await driver.pause(700);
        }
        await TabsPage.open('sessions');
        await this.tap('sessions-section-mine');
        await this.scrollTap('lyric-lab-card');
        await this.tap(`lyric-lab-section-${section}`);
    }

    async add(item: 'quick-idea-item' | 'new-song-item'): Promise<void> {
        await this.tap('lyric-lab-add-button');
        await this.tap(item);
    }
}

export default new GreywireLyricLabPage();
