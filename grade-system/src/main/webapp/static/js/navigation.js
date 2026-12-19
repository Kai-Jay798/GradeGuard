(() => {
    const navbar = document.querySelector('.navbar');
    const menus = navbar.querySelectorAll('details');

    function closeMenusOutside(target) {
        menus.forEach(menu => {
            if (!menu.contains(target)) menu.open = false;
        });
    }

    document.addEventListener('click', event => closeMenusOutside(event.target));
    document.addEventListener('focusin', event => closeMenusOutside(event.target));
    navbar.addEventListener('keydown', event => {
        const menu = event.target.closest('details[open]');
        if (event.key === 'Escape' && menu) {
            menu.open = false;
            menu.querySelector('summary').focus();
        }
    });

    const logout = navbar.querySelector('.logout-button');
    const dialog = document.getElementById('logoutDialog');
    if (logout && dialog.showModal) {
        logout.addEventListener('click', event => {
            event.preventDefault();
            dialog.showModal();
        });
    }

    // 从浏览器的前进/后退缓存恢复时，重新向服务器确认登录状态。
    window.addEventListener('pageshow', event => {
        if (event.persisted) location.replace(location.pathname + location.search);
    });
})();
