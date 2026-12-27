import EmojiData from '@/mastodon/features/emoji/emoji_data.json';
import { createAppSelector } from '@/mastodon/store/typed_functions';

export const PER_LINE = 5;
export const LINES = 4;

const UNICODE_EMOJI_IDS = new Set(
  EmojiData.categories.flatMap((category) => category.emojis),
);
const EMPTY_CUSTOM_EMOJIS: Record<
  string,
  { url: string; static_url: string }
> = {};

const DEFAULTS = [
  '+1',
  'grinning',
  'kissing_heart',
  'heart_eyes',
  'laughing',
  'stuck_out_tongue_winking_eye',
  'sweat_smile',
  'joy',
  'yum',
  'disappointed',
  'thinking_face',
  'weary',
  'sob',
  'sunglasses',
  'heart',
  'ok_hand',
  'fire',
  'rocket',
  'blush',
  'smile',
];

export const selectFrequentlyUsedEmoji = createAppSelector(
  [
    (state) =>
      state.settings.get('frequentlyUsedEmojis') as
        | Immutable.Map<string, number>
        | undefined,
    (state) =>
      (state.emojis?.custom ?? EMPTY_CUSTOM_EMOJIS) as Record<
        string,
        { url: string; static_url: string }
      >,
    (state) => state.emojis?.customLoaded ?? false,
  ],
  (emojiCounters, customEmojis, customLoaded) => {
    if (!emojiCounters) {
      return DEFAULTS;
    }
    let emojis = emojiCounters
      .toArray()
      .sort((a, b) => b[1] - a[1])
      .filter(
        ([emoji]) =>
          !customLoaded ||
          emoji in customEmojis ||
          UNICODE_EMOJI_IDS.has(emoji),
      )
      .slice(0, PER_LINE * LINES)
      .map(([emoji]) => emoji);

    if (emojis.length < DEFAULTS.length) {
      const uniqueDefaults = DEFAULTS.filter(
        (emoji) => !emojis.includes(emoji),
      );
      emojis = emojis.concat(
        uniqueDefaults.slice(0, DEFAULTS.length - emojis.length),
      );
    }

    return emojis;
  },
);
