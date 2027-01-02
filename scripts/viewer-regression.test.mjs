import assert from 'node:assert/strict';
import test from 'node:test';
import * as c from '../js-out/calcit.core.mjs';
import { comp_container, comp_viewer, grab_info, task_time } from '../js-out/app.comp.container.mjs';
import { updater } from '../js-out/app.updater.mjs';
import { read_store, write_store } from '../js-out/app.schema.mjs';
import { new_reel } from '../js-out/reel.typed.mjs';
import { child_pair_value, component_$q_, component_tree } from '../js-out/respo.util.detect.mjs';
import { make_string } from '../js-out/respo.render.html.mjs';
import { event__GT_edn } from '../js-out/respo.util.format.mjs';

const t = c.init_tags(['event', 'children', 'click', 'input', 'some', 'store', 'states', 'cursor', 'data', 'content', 'list?', 'error', 'value', 'tasks', 'working', 'finished', 'notes', 'text', 'time', 'created-time', 'finished-time', 'grouped-tasks', 'grouped-notes']);
const map = c._$n__$M_;
const field = (v, k) => c.option_$o_unwrap(c.get(v, k));
const nth = (v, i) => c.option_$o_unwrap(c.get(v, i));
const en = c._$n_enum_$o_nth;
const stamp = (day) => new Date(2026, 0, day, 12).getTime();
const task = map(t.text, 'working-fixture', t['created-time'], stamp(5));
const finished = map(t.text, 'finished-fixture', t['created-time'], stamp(5), t['finished-time'], stamp(6));
const note = map(t.text, 'note-fixture', t.time, stamp(7));
const fixture = map(t.tasks, map(t.working, map('working', task), t.finished, map('finished', finished)), t.notes, map('note', note));
const state = (content = '') => map(t.content, content, t['list?'], false, t.data, null, t.error, null);
const storeFor = (s) => read_store(map(t.states, map(t.data, s)));
const render = (store) => comp_container(new_reel(store), () => assert.fail('Editor operations must use app dispatch'));
function handler(node, kind, label = '') {
  if (component_$q_(node)) return handler(c.option_$o_unwrap(component_tree(node)), kind, label);
  const event = c.get(node, t.event);
  if (en(event, 0) === t.some && (!label || make_string(node).includes(`>${label}<`))) {
    const fn = c.get(c.option_$o_unwrap(event), kind);
    if (en(fn, 0) === t.some) return c.option_$o_unwrap(fn);
  }
  const children = c.get(node, t.children);
  if (en(children, 0) === t.some) {
    const pairs = c.option_$o_unwrap(children);
    for (let i = 0; i < c.count(pairs); i++) {
      const found = handler(child_pair_value(nth(pairs, i)), kind, label);
      if (found) return found;
    }
  }
}
function runEvent(fn, initial, event = null) {
  assert.equal(typeof fn, 'function');
  const ops = [];
  fn(event, (...args) => { assert.equal(args.length, 1); ops.push(args[0]); });
  assert.equal(ops.length, 1);
  return updater(initial, ops[0], 'event', 1);
}
test('restored cursor uses the same key union as viewer events', () => {
  const restoredCursor = (source) => field(read_store(c.parse_cirru_edn(source)), t.cursor);
  const mixed = restoredCursor('{} (:states $ {} (:cursor $ [] :root |section 2))');
  assert.ok(c._$e_(mixed, c.parse_cirru_edn('[] :root |section 2')));
  const saved = write_store(read_store(map(t.states, map(t.cursor, mixed))));
  assert.ok(c._$e_(field(field(saved, t.states), t.cursor), mixed));
  assert.equal(c.count(restoredCursor('{} (:states $ {})')), 0);
  assert.throws(() => restoredCursor('{} (:states $ {} (:cursor $ [] true))'), /decode-map-as/);
  const branches = map(t.data, 'tag-state', 'section', 'string-state', 2, 'number-state');
  const restored = write_store(read_store(map(t.states, branches)));
  for (const key of [t.data, 'section', 2]) {
    assert.equal(field(field(restored, t.states), key), field(branches, key));
  }
  assert.throws(() => read_store(map(t.states, map(true, 'invalid-key'))), /decode-map-as/);
});
test('finished time wins; unfinished task falls back to created time', () => {
  assert.equal(task_time(task), stamp(5));
  assert.equal(task_time(finished), stamp(6));
});
test('working/finished tasks and notes retain their separate day groups', () => {
  const info = grab_info(fixture);
  const tasks = field(info, t['grouped-tasks']);
  const notes = field(info, t['grouped-notes']);
  assert.equal(field(nth(field(tasks, '2026-01-05'), 0), t.text), 'working-fixture');
  assert.equal(field(nth(field(tasks, '2026-01-06'), 0), t.text), 'finished-fixture');
  assert.equal(field(nth(field(notes, '2026-01-07'), 0), t.text), 'note-fixture');
  const html = make_string(comp_viewer(info));
  for (const text of ['working-fixture', 'finished-fixture', 'note-fixture']) assert.ok(html.includes(text));
});
test('Read enters listing and Edit returns to source without losing data', () => {
  let store = storeFor(state(c.format_cirru_edn(fixture)));
  store = runEvent(handler(render(store), t.click, 'Read'), store);
  let s = field(field(store, t.states), t.data);
  assert.equal(field(s, t['list?']), true);
  assert.equal(c.option_$o_unwrap_or(c.get(s, t.error), null), null);
  assert.ok(make_string(render(store)).includes('working-fixture'));
  const saved = write_store(store);
  const restored = read_store(c.parse_cirru_edn(c.format_cirru_edn(saved)));
  assert.ok(make_string(render(restored)).includes('working-fixture'));
  const data = field(s, t.data);
  store = runEvent(handler(render(store), t.click, 'Edit'), store);
  s = field(field(store, t.states), t.data);
  assert.equal(field(s, t['list?']), false);
  assert.ok(c._$e_(field(s, t.data), data));
  assert.notEqual(en(c.get(field(store, t.states), t.states), 0), t.some);
});
test('text input updates state through a single Enum', () => {
  const store = storeFor(state());
  const event = event__GT_edn({ type: 'input', target: { value: 'fixture' } });
  const next = runEvent(handler(render(store), t.input), store, event);
  assert.equal(field(field(field(next, t.states), t.data), t.content), 'fixture');
});
for (const content of ['[] 1 2', '{} (:a']) {
  test(`invalid/non-map source stays editable: ${content}`, () => {
    const store = storeFor(state(content));
    const next = runEvent(handler(render(store), t.click, 'Read'), store);
    const s = field(field(next, t.states), t.data);
    assert.equal(field(s, t['list?']), false);
    assert.equal(typeof field(s, t.error), 'string');
    assert.ok(field(s, t.error).length > 0);
  });
}
test('empty valid task/note collections still render', () => {
  const info = grab_info(map(t.tasks, map(t.working, map(), t.finished, map()), t.notes, map()));
  assert.equal(typeof make_string(comp_viewer(info)), 'string');
  assert.equal(c.count(field(info, t['grouped-tasks'])), 0);
  assert.equal(c.count(field(info, t['grouped-notes'])), 0);
});
