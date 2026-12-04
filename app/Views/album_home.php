<!doctype html>
<html lang="en">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title><?= esc($title) ?></title>
    <link rel="stylesheet" href="<?= base_url('css/site.css') ?>">
</head>
<body>
    <main class="page">
        <p class="eyebrow">Photo Album</p>
        <h1><?= esc($title) ?></h1>
        <p class="intro">A private home for the moments worth keeping.</p>
        <p class="status">Signed in as <?= esc($user->email ?? '') ?>.</p>
        <form action="<?= url_to('logout') ?>" method="post">
            <?= csrf_field() ?>
            <button type="submit">Sign out</button>
        </form>
    </main>
</body>
</html>
