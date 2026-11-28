// Foxcore Retail 系统前端交互与 AJAX 请求工具集

function showModal(modalId) {
  const m = document.getElementById(modalId);
  if (m) m.classList.add('active');
}

function closeModal(modalId) {
  const m = document.getElementById(modalId);
  if (m) m.classList.remove('active');
}

// 统一轻量 Toast 提示框 (已适配移动端底栏避让与 2015 色系)
function showToast(message, duration = 2500) {
  let toast = document.getElementById('foxcore-toast');
  if (!toast) {
    toast = document.createElement('div');
    toast.id = 'foxcore-toast';
    document.body.appendChild(toast);
  }
  const isMob = isMobileClient();
  toast.style.cssText = `
    position: fixed;
    bottom: ${isMob ? 'calc(66px + env(safe-area-inset-bottom, 0px))' : '24px'};
    ${isMob ? 'left: 14px; right: 14px; max-width: 420px; margin: 0 auto;' : 'right: 24px;'};
    background: rgba(52, 73, 94, 0.95);
    backdrop-filter: blur(12px);
    -webkit-backdrop-filter: blur(12px);
    color: #ffffff;
    padding: 12px 20px;
    border-radius: 4px;
    border: 1px solid rgba(255, 255, 255, 0.15);
    box-shadow: 0 4px 16px rgba(0,0,0,0.25);
    font-size: 0.88rem;
    font-weight: 500;
    z-index: 9999;
    display: flex;
    align-items: center;
    justify-content: center;
    gap: 8px;
    opacity: 0;
    transform: translateY(10px);
    transition: opacity 0.2s ease, transform 0.2s ease;
    pointer-events: none;
  `;
  toast.innerText = message;
  toast.style.opacity = '1';
  toast.style.transform = 'translateY(0)';

  clearTimeout(toast._timer);
  toast._timer = setTimeout(() => {
    toast.style.opacity = '0';
    toast.style.transform = 'translateY(10px)';
  }, duration);
}

// 统一 API 请求封装
async function apiRequest(url, method = 'GET', body = null) {
  const options = {
    method: method,
    headers: {
      'Content-Type': 'application/json',
      'Accept': 'application/json'
    }
  };
  if (body && (method === 'POST' || method === 'PUT' || method === 'PATCH')) {
    options.body = JSON.stringify(body);
  }

  try {
    const res = await fetch(url, options);
    const data = await res.json();
    if (!res.ok) {
      const err = (data && (data.detail || data.message)) || `HTTP 错误 ${res.status}`;
      throw new Error(err);
    }
    return data;
  } catch (err) {
    console.error('API 请求异常:', err);
    throw err;
  }
}

// 格式化金额
function formatMoney(num) {
  if (num === null || num === undefined) return '$0.00';
  return '$' + parseFloat(num).toFixed(2);
}

// ==================== 客户购物车 LocalStorage 闭环 ====================
const CART_STORAGE_KEY = 'foxcore_customer_cart';

function getCart() {
  try {
    const raw = localStorage.getItem(CART_STORAGE_KEY);
    return raw ? JSON.parse(raw) : [];
  } catch (e) {
    console.error('解析购物车失败:', e);
    return [];
  }
}

function saveCart(cart) {
  try {
    localStorage.setItem(CART_STORAGE_KEY, JSON.stringify(cart));
  } catch (e) {
    console.error('保存购物车失败:', e);
  }
  updateCartBadge();
}

function updateCartBadge() {
  const cart = getCart();
  const totalQty = cart.reduce((sum, item) => sum + (item.quantity || 1), 0);
  ['cartCountBadge', 'mobileCartBadge'].forEach(id => {
    const badge = document.getElementById(id);
    if (!badge) return;
    badge.innerText = totalQty;
    if (totalQty > 0) {
      badge.style.display = 'inline-block';
    } else {
      badge.style.display = 'none'; // 0 件时隐藏角标
    }
  });
}

// ==================== 移动端设备识别与抽屉导航控制 ====================
function isMobileClient() {
  const uaMatch = /Android|webOS|iPhone|iPad|iPod|BlackBerry|IEMobile|Opera Mini/i.test(navigator.userAgent);
  const widthMatch = window.innerWidth <= 992;
  const touchMatch = ('ontouchstart' in window) || (navigator.maxTouchPoints > 0);
  return uaMatch || widthMatch || (touchMatch && window.innerWidth <= 1024);
}

function initMobileRecognition() {
  const isMobile = isMobileClient();
  if (isMobile) {
    document.documentElement.classList.add('is-mobile');
    document.body.classList.add('is-mobile');
    
    // 显式更新移动端识别状态标签
    const tag = document.getElementById('mobileDrawerStatusTag');
    if (tag) tag.style.display = 'inline-flex';
    
    const banner = document.getElementById('mobileDetectBanner');
    if (banner) banner.style.display = 'block';

    const devLabel = document.getElementById('deviceTypeLabel');
    if (devLabel) devLabel.innerText = '移动端触控模式已就绪';
  } else {
    document.documentElement.classList.remove('is-mobile');
    document.body.classList.remove('is-mobile');
  }
}

function toggleSidebar() {
  const isOpen = document.body.classList.contains('sidebar-open');
  if (isOpen) {
    closeSidebar();
  } else {
    openSidebar();
  }
}

function openSidebar() {
  document.body.classList.add('sidebar-open');
  const sb = document.querySelector('.sidebar');
  if (sb) sb.classList.add('open');
}

function closeSidebar() {
  document.body.classList.remove('sidebar-open');
  const sb = document.querySelector('.sidebar');
  if (sb) sb.classList.remove('open');
}

// 监听触控滑动手势与 ESC 按键，提供纯原生质感
document.addEventListener('keydown', (e) => {
  if (e.key === 'Escape') closeSidebar();
});

let _touchStartX = 0;
let _touchStartY = 0;
document.addEventListener('touchstart', (e) => {
  if (e.touches && e.touches[0]) {
    _touchStartX = e.touches[0].clientX;
    _touchStartY = e.touches[0].clientY;
  }
}, { passive: true });

document.addEventListener('touchend', (e) => {
  if (e.changedTouches && e.changedTouches[0]) {
    const diffX = e.changedTouches[0].clientX - _touchStartX;
    const diffY = e.changedTouches[0].clientY - _touchStartY;
    // 当侧栏处于打开状态，从右往左轻扫 (>50px) 快速关起
    if (document.body.classList.contains('sidebar-open') && diffX < -50 && Math.abs(diffY) < 60) {
      closeSidebar();
    }
  }
}, { passive: true });

function addToCart(productId, name, price) {
  const cart = getCart();
  const existing = cart.find(item => item.product_id === productId);
  if (existing) {
    existing.quantity = (existing.quantity || 1) + 1;
  } else {
    cart.push({
      product_id: productId,
      name: name,
      price: parseFloat(price),
      quantity: 1
    });
  }
  saveCart(cart);
  showToast(`已成功添加 "${name}" 至购物车！`);
}

document.addEventListener('DOMContentLoaded', () => {
  initMobileRecognition();
  updateCartBadge();
});

window.addEventListener('resize', () => {
  initMobileRecognition();
});
