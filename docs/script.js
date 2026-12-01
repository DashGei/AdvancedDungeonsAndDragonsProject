function shiftTooltip(frame, isExpanded) {
  if (!frame || !frame.dataset.baseTop) return;
  var baseTop = parseFloat(frame.dataset.baseTop);

  if (isExpanded) {
    // Moves up 400px, stopping at least 16px from the top of the screen
    frame.style.top = Math.max(16, baseTop - 400) + 'px';
  } else {
    frame.style.top = baseTop + 'px';
  }
}

document.querySelectorAll('.tooltip-trigger').forEach(function(trigger) {
  var closeTimer;
  var frame = trigger.querySelector('span.tt-frame');
  if (!frame) return;

  function openTooltip() {
    clearTimeout(closeTimer);
    trigger.classList.add('is-open');

    var wordRect = trigger.getBoundingClientRect();
    var tipRect = frame.getBoundingClientRect();

    var left = wordRect.left + (wordRect.width / 2) - (tipRect.width / 2);
    var maxLeft = window.innerWidth - tipRect.width - 16;
    left = Math.max(16, Math.min(left, maxLeft));

    var top = wordRect.top - tipRect.height;
    if (top < 16) {
      top = wordRect.bottom;
    }

    frame.dataset.baseTop = top;
    frame.style.left = left + 'px';
    frame.style.top = top + 'px';
  }

  function closeTooltip() {
    clearTimeout(closeTimer);
    closeTimer = setTimeout(function() {
      // Do NOT close if the cursor is still over the trigger, text, or iframe
      if (trigger.matches(':hover') || frame.matches(':hover')) {
        return;
      }

      trigger.classList.remove('is-open');

      // Wait 200ms for the fade-out to finish before resetting position & button
      setTimeout(function() {
        if (trigger.classList.contains('is-open')) return; // Cancel if re-opened

        shiftTooltip(frame, false);

        var scopes = [frame];
        var iframe = frame.querySelector('iframe');
        if (iframe) {
          try {
            if (iframe.contentDocument) scopes.push(iframe.contentDocument);
          } catch (e) {}
        }

        scopes.forEach(function(doc) {
          var buttons = doc.querySelectorAll('.collapseButton, .openbutton');
          for (var i = 0; i < buttons.length; i++) {
            buttons[i].classList.remove('active');
            var content = buttons[i].nextElementSibling;
            if (content) content.style.display = 'none';
          }
        });
      }, 200);
    }, 50);
  }

  trigger.addEventListener('mouseenter', openTooltip);
  trigger.addEventListener('mouseleave', closeTooltip);
  frame.addEventListener('mouseenter', function() { clearTimeout(closeTimer); });
  frame.addEventListener('mouseleave', closeTooltip);
});

function setupCollapsibleButtons(doc, parentFrame) {
  var coll = doc.querySelectorAll('.collapseButton, .openbutton');
  for (var i = 0; i < coll.length; i++) {
    // Prevent attaching duplicate listeners if already bound
    if (coll[i].dataset.bound) continue;
    coll[i].dataset.bound = 'true';

    coll[i].addEventListener('click', function() {
      this.classList.toggle('active');
      var isExpanded = this.classList.contains('active');
      var content = this.nextElementSibling;
      if (content) {
        content.style.display = isExpanded ? 'block' : 'none';
      }

      var targetFrame = parentFrame || this.closest('span.tt-frame');
      shiftTooltip(targetFrame, isExpanded);
    });
  }
}

// 1. Bind buttons in the main document
setupCollapsibleButtons(document, null);

// 2. Bind buttons inside any same-origin tooltip iframes (whether already loaded or loading)
document.querySelectorAll('span.tt-frame iframe').forEach(function(iframe) {
  var parentFrame = iframe.closest('span.tt-frame');

  function bindIframe() {
    try {
      if (iframe.contentDocument) {
        setupCollapsibleButtons(iframe.contentDocument, parentFrame);
      }
    } catch (e) {}
  }

  if (iframe.contentDocument && iframe.contentDocument.readyState === 'complete') {
    bindIframe();
  }
  iframe.addEventListener('load', bindIframe);
});

window.addEventListener('load', function() {
  document.body.classList.remove('no-transition');
});
