(() => {
    const days = Array.from(document.querySelectorAll('.trend-day'));
    const counts = days.map(day => Number(day.dataset.hits));
    const peak = Math.max(1, ...counts);
    const levels = counts.map(count => count / peak);
    days.forEach((day, index) => {
        day.style.setProperty('--level', `${levels[index] * 100}%`);
    });

    // 折线与可键盘访问的日期链接共享网格，窗口缩放时按实际像素重新绘制。
    const canvas = document.querySelector('.trend-plot canvas');
    function drawTrend() {
        const {width, height} = canvas.getBoundingClientRect();
        const scale = window.devicePixelRatio || 1;
        canvas.width = Math.round(width * scale);
        canvas.height = Math.round(height * scale);
        const context = canvas.getContext('2d');
        context.scale(scale, scale);
        const step = width / days.length;
        const line = new Path2D();
        levels.forEach((level, index) => {
            line.lineTo((index + 0.5) * step, (1 - level) * height);
        });
        context.lineWidth = 2.5;
        context.strokeStyle = getComputedStyle(canvas).getPropertyValue('--blue');
        context.stroke(line);

        line.lineTo(width - step / 2, height);
        line.lineTo(step / 2, height);
        const shade = context.createLinearGradient(0, 0, 0, height);
        shade.addColorStop(0, 'rgba(37, 94, 220, .20)');
        shade.addColorStop(1, 'rgba(37, 94, 220, .02)');
        context.fillStyle = shade;
        context.fill(line);
    }
    if (canvas) new ResizeObserver(drawTrend).observe(canvas);

    const ring = document.querySelector('.role-ring');
    if (ring) {
        const roles = Array.from(document.querySelectorAll('.role-row'));
        const total = roles.reduce((sum, row) => sum + Number(row.dataset.hits), 0);
        if (!total) return;
        let cumulative = 0;
        const segments = roles.map(row => {
            const start = cumulative;
            cumulative += Number(row.dataset.hits);
            const color = getComputedStyle(row).getPropertyValue('--color');
            return `${color} ${start / total * 100}% ${cumulative / total * 100}%`;
        });
        ring.style.background = `conic-gradient(${segments.join(',')})`;
    }
})();
