const selection = document.getElementById('analysis-selection');
const selectPage = document.getElementById('select-page');
if (selection && selectPage) {
    const limit = Number(selection.dataset.limit);
    const checkboxes = Array.from(selection.querySelectorAll('input[name="id"]'));
    const submit = selection.querySelector('button[type="submit"]');
    const count = document.getElementById('selection-count');

    function updateSelection() {
        const selected = checkboxes.filter(box => box.checked).length;
        count.textContent = `已选 ${selected} / ${limit} 条`;
        selectPage.checked = checkboxes.slice(0, limit).every(box => box.checked);
        selectPage.indeterminate = selected > 0 && !selectPage.checked;
        submit.disabled = selected === 0 || selected > limit;
        checkboxes.forEach(box => {
            box.disabled = !box.checked && selected >= limit;
            box.closest('tr').classList.toggle('selected', box.checked);
        });
    }

    selectPage.addEventListener('change', () => {
        checkboxes.forEach((box, index) => {
            box.checked = selectPage.checked && index < limit;
        });
    });
    selection.addEventListener('change', updateSelection);
    window.addEventListener('pageshow', updateSelection);
    updateSelection();
}

const confirmation = document.getElementById('analysis-confirm');
if (confirmation) {
    confirmation.addEventListener('submit', () => {
        confirmation.querySelector('button').disabled = true;
        confirmation.querySelector('[role="status"]').textContent = '正在分析，请稍候…';
    });
    window.addEventListener('pageshow', event => {
        if (event.persisted && confirmation.querySelector('button').disabled) location.reload();
    });
}
