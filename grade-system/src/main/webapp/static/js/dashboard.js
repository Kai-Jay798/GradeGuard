(() => {
    const semester = document.getElementById('dashboardSemester');
    const colleges = document.getElementById('collegeChart');
    const majors = document.getElementById('majorChart');
    const records = document.getElementById('gradeRecords');
    document.getElementById('showGradeRecords').addEventListener('click', () => records.showModal());

    function bar(label, amount, maximum, unit) {
        const track = document.createElement('span');
        track.className = 'bar-track';
        const fill = document.createElement('i');
        fill.style.width = `${amount / maximum * 100}%`;
        if (amount > 0) track.append(fill);

        const value = document.createElement('b');
        value.textContent = amount == null ? '—' : `${amount}${unit}`;
        const metric = document.createElement('div');
        metric.className = 'comparison-metric';
        metric.title = `${label} ${value.textContent}`;
        metric.append(track, value);
        return metric;
    }

    function render(chart, rows) {
        if (!rows.length) {
            chart.textContent = '该学期暂无成绩';
            return;
        }
        const maxStudents = Math.max(1, ...rows.map(row => row.student_count));
        const items = rows.map(row => {
            const item = document.createElement('div');
            item.className = 'comparison-row';
            const name = document.createElement('span');
            name.textContent = chart === colleges ? row.college_name : row.major_name;
            item.append(name);
            if (chart === colleges) item.append(bar('学生数', row.student_count, maxStudents, ' 人'));
            item.append(bar('平均分', row.avg_score, 100, ' 分'));
            if (chart === majors) item.append(bar('及格率', row.pass_rate, 100, '%'));
            return item;
        });
        chart.replaceChildren(...items);
    }

    async function load(chart, signal) {
        chart.textContent = '正在加载…';
        try {
            const url = new URL(chart.dataset.url, location.origin);
            url.searchParams.set('semester', semester.value);
            const response = await fetch(url, {signal});
            if (!response.ok) throw new Error();
            const rows = await response.json();
            if (!signal.aborted) render(chart, rows || []);
        } catch (error) {
            if (!signal.aborted) chart.textContent = '统计数据加载失败，请刷新后重试。';
        }
    }

    let request;
    function refresh() {
        if (request) request.abort();
        request = new AbortController();
        [colleges, majors].forEach(chart => {
            if (semester.value) load(chart, request.signal);
            else chart.textContent = '暂无成绩';
        });
    }
    semester.addEventListener('change', refresh);
    refresh();
})();
