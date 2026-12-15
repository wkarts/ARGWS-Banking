<?php
declare(strict_types=1);
namespace App\Providers;

use Argws\Banking\Banking;
use Illuminate\Support\ServiceProvider;

final class BankingServiceProvider extends ServiceProvider
{
    public function register(): void
    {
        $this->app->scoped(Banking::class, static function(): Banking {
            // Para multiempresa, resolva o arquivo pelo contexto autenticado.
            $path = storage_path('app/private/argws/profile.json');
            $profile = json_decode(file_get_contents($path), true, 512, JSON_THROW_ON_ERROR);
            if (!is_array($profile)) throw new \RuntimeException('Perfil bancário inválido');
            return new Banking($profile);
        });
    }
}
