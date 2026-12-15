<?php
declare(strict_types=1);
namespace Argws\Banking;

interface Transport
{
    public function send(string $provider, array $options, array $request, ?string $key): array;
}
