<?php

if (session_status() === PHP_SESSION_NONE) {
    ini_set('session.use_strict_mode', '1');

    session_set_cookie_params([
        'lifetime' => 0,
        'path' => '/',
        'secure' => !empty($_SERVER['HTTPS'])
                    && $_SERVER['HTTPS'] !== 'off',
        'httponly' => true,
        'samesite' => 'Lax'
    ]);

    session_start();
}

// Authentication check
function is_logged_in(): bool {
    return isset($_SESSION['UserID']);
}

// Administrator check
function is_admin(): bool {
    return is_logged_in() &&
           ($_SESSION['Role'] ?? '') === 'admin';
}

// Require authentication
function require_login(): void {
    if (!is_logged_in()) {
        header('Location: /login.php');
        exit;
    }
}

// Require administrator privileges
function require_admin(): void {
    require_login();

    if (!is_admin()) {
        http_response_code(403);
        exit('Access denied.');
    }
}

// Compatibility functions
function isLoggedIn(): bool {
    return is_logged_in();
}

function isAdmin(): bool {
    return is_admin();
}

function requireLogin(): void {
    require_login();
}

function requireAdmin(): void {
    require_admin();
}