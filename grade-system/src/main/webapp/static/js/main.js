/**
 * 学生成绩发布系统 - 主脚本
 */

// 消息提示自动消失
document.addEventListener('DOMContentLoaded', function() {
    var alerts = document.querySelectorAll('.alert');
    alerts.forEach(function(alert) {
        setTimeout(function() {
            alert.style.opacity = '0';
            alert.style.transition = 'opacity 0.5s';
            setTimeout(function() { alert.style.display = 'none'; }, 500);
        }, 3000);
    });

    // 表格行点击高亮
    var rows = document.querySelectorAll('.data-table tbody tr');
    rows.forEach(function(row) {
        row.addEventListener('click', function() {
            rows.forEach(function(r) { r.classList.remove('selected'); });
            this.classList.add('selected');
        });
    });
});

// 确认对话框通用函数
function confirmAction(message) {
    return confirm(message || '确认执行此操作？');
}
