const CODE = `(function () {
  var els = Array.prototype.slice.call(document.querySelectorAll('[data-moment]'));
  if (!els.length) return;
  import('/assets/moments/lib.js').then(function (lib) {
    els.forEach(function (el) {
      var id = el.getAttribute('data-moment');
      var opts = {};
      try { opts = JSON.parse(el.getAttribute('data-moment-opts') || '{}'); } catch (e) {}
      import('/assets/moments/' + id + '/moment.js').then(function (mod) {
        try {
          el.__moment = mod.default(el, opts, lib);
          el.setAttribute('data-moment-mounted', '');
        } catch (e) {
          el.setAttribute('data-moment-failed', String(e).slice(0, 120));
        }
      }).catch(function (e) {
        el.setAttribute('data-moment-failed', String(e).slice(0, 120));
      });
    });
  });
})();`;

export default function MomentScript() {
  return <script type="module" dangerouslySetInnerHTML={{ __html: CODE }} />;
}
