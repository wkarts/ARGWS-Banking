<?php
declare(strict_types=1);
namespace Argws\Banking;

final class BankingException extends \RuntimeException
{
    public function __construct(string $error, int $status=0, public readonly array $details=[])
    {
        parent::__construct($error, $status);
    }
}
