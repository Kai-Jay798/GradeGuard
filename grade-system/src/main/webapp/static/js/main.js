// 窄屏下按记录展示，列名来自同一张表的表头。
function labelRecords(root) {
    root.querySelectorAll('.records').forEach(table => {
        const labels = Array.from(table.tHead.rows[0].cells, cell => cell.textContent);
        table.querySelectorAll('tbody td:not([colspan])').forEach(cell => {
            cell.dataset.label = labels[cell.cellIndex];
        });
        table.classList.add('labelled');
    });
}
labelRecords(document);

const addForm = document.getElementById('addForm');
if (addForm) {
    document.getElementById('addRecord').addEventListener('click', () => addForm.showModal());
    document.getElementById('cancelAdd').addEventListener('click', () => addForm.close());
    addForm.addEventListener('close', () => addForm.querySelector('form').reset());
}
document.querySelectorAll('[data-confirm]').forEach(link => {
    link.addEventListener('click', event => {
        if (!window.confirm(link.dataset.confirm)) event.preventDefault();
    });
});

const resetDialog = document.getElementById('resetDialog');
if (resetDialog) {
    const form = resetDialog.querySelector('form');
    document.querySelectorAll('[data-reset-id]').forEach(button => {
        button.addEventListener('click', () => {
            document.getElementById('resetLogin').textContent = button.closest('tr').cells[0].textContent;
            form.action = form.dataset.resetUrl + button.dataset.resetId;
            resetDialog.showModal();
        });
    });
    document.getElementById('cancelReset').addEventListener('click', () => resetDialog.close());
    resetDialog.addEventListener('close', () => {
        form.reset();
        form.elements.confirmPassword.setCustomValidity('');
    });
}

const confirmation = document.getElementById('confirmPwd');
if (confirmation) {
    const password = document.getElementById('newPwd');
    confirmation.form.addEventListener('input', () => {
        const mismatch = confirmation.value && password.value !== confirmation.value;
        confirmation.setCustomValidity(mismatch ? '两次输入的新密码不一致' : '');
    });
}

const gradeLevels = Array.from(document.querySelectorAll('#gradeLevels option'));
document.querySelectorAll('input[name="scores"]').forEach(input => {
    const label = input.closest('tr').querySelector('.grade-label');
    function updateLevel() {
        const score = input.valueAsNumber;
        const match = gradeLevels.find(option => score >= Number(option.dataset.min) && score <= Number(option.dataset.max));
        let level = match ? match.textContent : '未定级';
        if (!input.validity.valid) level = '分数无效';
        else if (Number.isNaN(score)) level = '未录入';
        label.dataset.grade = level;
        label.textContent = level;
    }
    updateLevel();
    input.addEventListener('input', updateLevel);
});
