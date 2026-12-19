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

const questionForm = document.getElementById('analysis-question');
if (questionForm) {
    const input = questionForm.elements.question;
    const length = document.getElementById('question-length');
    const suggestions = questionForm.querySelector('.chat-suggestions');

    function updateQuestion() {
        length.textContent = `${input.value.length} / ${input.maxLength}`;
        input.setCustomValidity(input.value && !input.value.trim() ? '请输入问题。' : '');
    }

    suggestions.hidden = false;
    suggestions.querySelectorAll('button').forEach(button => {
        button.addEventListener('click', () => {
            input.value = button.textContent;
            updateQuestion();
            input.focus();
        });
    });
    input.addEventListener('input', updateQuestion);
    updateQuestion();
}

const analysisForm = questionForm || document.getElementById('analysis-confirm');
if (analysisForm) {
    const submit = analysisForm.querySelector('button[type="submit"]');
    analysisForm.addEventListener('submit', event => {
        if (submit.disabled) {
            event.preventDefault();
            return;
        }
        submit.disabled = true;
        analysisForm.querySelector('[role="status"]').textContent = questionForm ? '正在生成回答，请稍候…' : '正在分析，请稍候…';
        if (questionForm) {
            questionForm.elements.question.readOnly = true;
            questionForm.querySelector('.chat-suggestions').hidden = true;
        }
    });
    window.addEventListener('pageshow', event => {
        if (event.persisted && submit.disabled) location.reload();
    });
}
