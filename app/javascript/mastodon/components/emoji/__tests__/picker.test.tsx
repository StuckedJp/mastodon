import type { EmojiData, PickerProps } from 'emoji-mart';
import { PureComponent } from 'react';

import { act, fireEvent, render, screen } from '@/testing/rendering';
import type * as Store from '@/mastodon/store';

import { EmojiDropdown } from '../picker';

vi.mock('@/mastodon/store', async (importOriginal) => {
  const actual = await importOriginal<typeof Store>();

  return {
    ...actual,
    useAppDispatch: () => vi.fn(),
    useAppSelector: (selector: (state: never) => unknown) =>
      selector({ settings: { get: () => undefined } } as never),
  };
});

vi.mock('@/mastodon/features/emoji/emoji_picker', () => ({
  Emoji: () => null,
  Picker: class MockPicker extends PureComponent<PickerProps> {
    handlePick: React.MouseEventHandler<HTMLButtonElement> = (event) => {
      this.props.onClick?.(
        {
          id: 'grinning',
          name: 'Grinning',
          colons: ':grinning:',
          emoticons: [],
          unified: '1F600',
          skin: null,
          native: '😀',
        } satisfies EmojiData,
        event,
      );
    };

    render() {
      return (
        <>
          <input
            type='search'
            aria-label='Search'
            data-autofocus={this.props.autoFocus}
            autoFocus={this.props.autoFocus}
          />
          <button type='button' onClick={this.handlePick}>
            Pick emoji
          </button>
        </>
      );
    }
  },
}));

vi.mock('@/mastodon/components/menu/card', () => ({
  MenuCard: ({
    children,
    ...props
  }: React.ComponentProps<'div'>) => <div {...props}>{children}</div>,
}));

describe('<EmojiDropdown />', () => {
  afterEach(() => {
    vi.unstubAllGlobals();
  });

  it('focuses the search input when autofocus is enabled after the picker mounted', async () => {
    let requestFrame: FrameRequestCallback | undefined;
    vi.stubGlobal(
      'requestAnimationFrame',
      (callback: FrameRequestCallback) => {
        requestFrame = callback;
        return 1;
      },
    );
    vi.stubGlobal('cancelAnimationFrame', vi.fn());

    render(
      <EmojiDropdown
        onClose={vi.fn()}
        onPick={vi.fn()}
        style={{}}
        data-popover-placement='bottom'
      />,
    );

    const searchInput = await screen.findByLabelText('Search');
    expect(document.activeElement).not.toBe(searchInput);
    expect(requestFrame).toBeDefined();

    act(() => {
      requestFrame?.(0);
    });

    expect(searchInput.getAttribute('data-autofocus')).toBe('true');
    expect(document.activeElement).toBe(searchInput);
  });

  it.each([
    { ctrlKey: false, closePicker: true },
    { ctrlKey: true, closePicker: false },
  ])(
    'reports whether selecting an emoji closes the picker: $closePicker',
    async ({ ctrlKey, closePicker }) => {
      const onClose = vi.fn();
      const onPick = vi.fn();

      render(
        <EmojiDropdown
          onClose={onClose}
          onPick={onPick}
          style={{}}
          data-popover-placement='bottom'
        />,
      );

      fireEvent.click(await screen.findByText('Pick emoji'), { ctrlKey });

      expect(onClose).toHaveBeenCalledTimes(closePicker ? 1 : 0);
      expect(onPick).toHaveBeenCalledWith(
        expect.objectContaining({ native: '😀' }),
        closePicker,
      );
    },
  );
});
