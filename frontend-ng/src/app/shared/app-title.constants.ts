/**
 * Title tab trình duyệt theo "chế độ" hệ thống:
 * - ESS (SYS_TYPE=1): trang mặc định sau khi đăng nhập.
 * - HR Management System (SYS_TYPE=0): mở ở tab trình duyệt riêng (link /sys/hrm, target=_blank).
 * Là tên sản phẩm nên không dịch theo ngôn ngữ. index.html cũng đặt sẵn title này (trước khi Angular khởi động).
 */
export const ESS_APP_TITLE = 'HVV HR ESS System';
export const HRM_APP_TITLE = 'HVV HR Management System';
