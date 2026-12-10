// ui-demo's page. It hears the server the way a FiveM NUI page does: `message` events whose `data` has an
// `action`. It answers with `sawgrass.emitServer` and takes the input with `sawgrass.setFocus`, since `fetch`
// callbacks need client scripts (see ../server/main.luau). Everything shown is set as text, never as HTML.
(() => {
  'use strict';

  const resource = typeof GetParentResourceName === 'function' ? GetParentResourceName() : 'ui-demo';
  const bridge = window.sawgrass;
  const $ = (id) => document.getElementById(id);
  const panel = $('panel');
  const text = $('text');
  const status = $('status');

  const showNotes = (data) => {
    const notes = Array.isArray(data.notes) ? data.notes : [];
    const list = $('notes');
    list.replaceChildren();
    for (const note of notes) {
      const item = document.createElement('li');
      const from = document.createElement('span');
      from.className = 'from';
      from.textContent = String(note.from);
      item.append(from, String(note.text));
      list.append(item);
    }
    $('empty').hidden = notes.length > 0;
    const online = Number(data.online) || 0;
    $('online').textContent = online === 1 ? '1 player online' : `${online} players online`;
  };

  const open = (data) => {
    $('welcome').textContent = `Hello, ${String(data.name)}. This page is served by the ${resource} resource.`;
    showNotes(data);
    status.textContent = '';
    panel.hidden = false;
    if (bridge) bridge.setFocus(true, true);
    text.focus();
  };

  const close = () => {
    if (panel.hidden) return;
    panel.hidden = true;
    if (bridge) {
      bridge.setFocus(false, false);
      bridge.emitServer(`${resource}:close`);
    }
  };

  window.addEventListener('message', (event) => {
    const data = event.data;
    if (!data || typeof data !== 'object') return;
    if (data.action === 'open') open(data);
    else if (data.action === 'notes') showNotes(data);
  });

  $('write').addEventListener('submit', (event) => {
    event.preventDefault();
    const note = text.value.trim();
    if (note === '' || !bridge) return;
    bridge.emitServer(`${resource}:note`, note).then((sent) => {
      status.textContent = sent ? '' : 'Not sent: wait a moment and try again.';
    });
    text.value = '';
  });

  $('close').addEventListener('click', close);
  window.addEventListener('keydown', (event) => {
    if (event.key === 'Escape') close();
  });

  // Opened in an ordinary browser, without the web host's bridge: show the panel with sample data, to work on the
  // page's look.
  if (!bridge) {
    open({ name: 'Preview', online: 2, notes: [{ from: 'Preview', text: 'A note from the preview.' }] });
  }
})();
