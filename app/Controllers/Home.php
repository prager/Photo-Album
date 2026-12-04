<?php

namespace App\Controllers;

class Home extends BaseController
{
    public function index(): string
    {
        return view('album_home', [
            'title' => 'Photo Album',
            'user'  => auth()->user(),
        ]);
    }
}
