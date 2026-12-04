<?php

use CodeIgniter\Router\RouteCollection;

/** @var RouteCollection $routes */
$routes->get('/', 'Home::index', ['filter' => 'session']);
$routes->get('login', '\CodeIgniter\Shield\Controllers\LoginController::loginView', [
    'as'     => 'login',
    'filter' => 'auth-rates',
]);
$routes->post('login', '\CodeIgniter\Shield\Controllers\LoginController::loginAction', [
    'filter' => 'auth-rates',
]);
$routes->post('logout', '\CodeIgniter\Shield\Controllers\LoginController::logoutAction', [
    'as'     => 'logout',
    'filter' => 'session',
]);
