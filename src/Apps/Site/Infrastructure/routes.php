<?php

declare(strict_types=1);

use Gaby\Apps\Site\Infrastructure\Http\SiteController;
use Slim\App;

$app->get('/', [SiteController::class, 'home']);
