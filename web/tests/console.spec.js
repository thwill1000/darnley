import { describe, it, expect } from 'vitest';
import { markupToHtml, escapeHtml } from '../src/console.js';

// Ports the markup-only tests from mmbasic/src/tests/tst_console.bas
// (test_markup_* and test_mrk_split_*) - the ones that exercise
// con.parse_markup() itself, with no word-wrap/paging involved. Mirrors
// stub_markup_cb()'s log format: plain text is appended as-is, a
// coloured segment is appended as "<colour:text>".

const span = (c, t) => `<span class="colour-${c}">${t}</span>`;

describe('escapeHtml()', () => {
  it('escapes & before < and >', () => expect(escapeHtml('&lt;')).toBe('&amp;lt;'));
});

describe('markupToHtml()', () => {
  it('leaves plain text unchanged', () => expect(markupToHtml('hello world')).toBe('hello world'));
  it('a span in the middle', () =>
    expect(markupToHtml('The [[red:knife]] lies here')).toBe(`The ${span('red', 'knife')} lies here`));
  it('two spans', () =>
    expect(markupToHtml('[[cyan:note]] and [[red:blood]]')).toBe(`${span('cyan', 'note')} and ${span('red', 'blood')}`));
  it('adjacent spans', () =>
    expect(markupToHtml('[[red:blood]][[cyan:stain]]')).toBe(span('red', 'blood') + span('cyan', 'stain')));
  it('an empty span', () => expect(markupToHtml('[[red:]]')).toBe(span('red', '')));
  it('empty colour is literal', () => expect(markupToHtml('[[:text]]')).toBe('[[:text]]'));
  it('unclosed is literal', () => expect(markupToHtml('hello [[world')).toBe('hello [[world'));
  it('no colon is literal', () => expect(markupToHtml('[[redtext]]')).toBe('[[redtext]]'));
  it('colon after the close is literal', () => expect(markupToHtml('[[text]]:rest')).toBe('[[text]]:rest'));
  it('empty input', () => expect(markupToHtml('')).toBe(''));
  it('a span may contain a newline', () =>
    expect(markupToHtml('[[green:a\nb]]')).toBe(span('green', 'a\nb')));
  it('escapes HTML in plain text and in span bodies', () => {
    expect(markupToHtml('Fribourg & Treyer <b>')).toBe('Fribourg &amp; Treyer &lt;b&gt;');
    expect(markupToHtml('[[red:<script>]]')).toBe(span('red', '&lt;script&gt;'));
  });
  it('renders backticks as double-quotes in plain text and span bodies', () => {
    expect(markupToHtml('The cat heard `bang,` then slept.')).toBe('The cat heard "bang," then slept.');
    expect(markupToHtml('[[red:`bang,`]]')).toBe(span('red', '"bang,"'));
  });
});

describe('markupToHtml() links option', () => {
  it('adds the link class to green spans only when links is true', () => {
    expect(markupToHtml('[[green:Hall]]', { links: true })).toBe('<span class="colour-green link">Hall</span>');
    expect(markupToHtml('[[green:Hall]]')).toBe('<span class="colour-green">Hall</span>');
    expect(markupToHtml('[[red:x]]', { links: true })).toBe('<span class="colour-red">x</span>');
  });
});

describe('markupToHtml() speech bubble', () => {
  const BUBBLE = '<span class="talk" role="button" title="Talk">\u{1F4AC}</span>';
  const always = () => true;

  it('follows a linked green span, outside it', () => {
    expect(markupToHtml('[[green:Sarah Darnley]]', { links: true, isSpeakable: always })).toBe(
      span('green', 'Sarah Darnley').replace('colour-green', 'colour-green link') + BUBBLE,
    );
  });

  it('is not added without the links option', () => {
    expect(markupToHtml('[[green:Sarah Darnley]]', { isSpeakable: always })).toBe(span('green', 'Sarah Darnley'));
  });

  it('is not added when isSpeakable() returns false', () => {
    const html = markupToHtml('[[green:Hall]]', { links: true, isSpeakable: () => false });
    expect(html).not.toContain('talk');
  });

  it('is not added when no isSpeakable() is supplied', () => {
    expect(markupToHtml('[[green:Hall]]', { links: true })).not.toContain('talk');
  });

  it('is not added for non-green spans', () => {
    expect(markupToHtml('[[red:Sarah]]', { links: true, isSpeakable: always })).toBe(span('red', 'Sarah'));
  });

  it('passes each span\'s text to isSpeakable() and bubbles only those that qualify', () => {
    const seen = [];
    const html = markupToHtml('[[green:Sarah]] and [[green:Hall]]', {
      links: true,
      isSpeakable: (t) => { seen.push(t); return t === 'Sarah'; },
    });
    expect(seen).toEqual(['Sarah', 'Hall']);
    expect(html.match(/class="talk"/g)).toHaveLength(1);
    expect(html.indexOf('talk')).toBeLessThan(html.indexOf('Hall'));
  });
});
