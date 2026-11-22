import { Map as ImmutableMap } from 'immutable';

import { selectFrequentlyUsedEmoji } from './selectors';

describe('selectFrequentlyUsedEmoji', () => {
  it('returns up to 20 recently used emojis', () => {
    const frequentlyUsedEmojis = ImmutableMap(
      Array.from({ length: 25 }, (_, index) => [
        `emoji-${index}`,
        index,
      ]),
    );
    const state = {
      settings: ImmutableMap({ frequentlyUsedEmojis }),
    } as never;

    expect(selectFrequentlyUsedEmoji(state)).toHaveLength(20);
    expect(selectFrequentlyUsedEmoji(state)[0]).toBe('emoji-24');
  });

  it('fills the recent list with defaults up to 20 emojis', () => {
    const state = {
      settings: ImmutableMap({ frequentlyUsedEmojis: ImmutableMap() }),
    } as never;

    expect(selectFrequentlyUsedEmoji(state)).toHaveLength(20);
  });

  it('returns emojis ordered by most recent use', () => {
    const state = {
      settings: ImmutableMap({
        frequentlyUsedEmojis: ImmutableMap({
          first: 100,
          second: 200,
          third: 300,
        }),
      }),
    } as never;

    expect(selectFrequentlyUsedEmoji(state).slice(0, 3)).toEqual([
      'third',
      'second',
      'first',
    ]);
  });

  it('prefers timestamp values over legacy frequency values', () => {
    const state = {
      settings: ImmutableMap({
        frequentlyUsedEmojis: ImmutableMap({
          legacy: 10,
          recent: 1_700_000_000_000,
        }),
      }),
    } as never;

    expect(selectFrequentlyUsedEmoji(state)[0]).toBe('recent');
  });

  it('excludes deleted custom emojis from the recent list', () => {
    const state = {
      settings: ImmutableMap({
        frequentlyUsedEmojis: ImmutableMap({
          deleted_custom: 1_700_000_000_002,
          active_custom: 1_700_000_000_001,
          heart: 1_700_000_000_000,
        }),
      }),
      emojis: {
        custom: {
          active_custom: {
            url: '/active.gif',
            static_url: '/active.png',
          },
        },
        customLoaded: true,
      },
    } as never;

    expect(selectFrequentlyUsedEmoji(state)).not.toContain('deleted_custom');
    expect(selectFrequentlyUsedEmoji(state)[0]).toBe('active_custom');
  });
});
