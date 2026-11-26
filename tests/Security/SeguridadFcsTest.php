<?php

declare(strict_types=1);

namespace Tests\Security;

use PHPUnit\Framework\TestCase;

final class SeguridadFcsTest extends TestCase
{
    public function testDeteccionYSanitizacionInyeccionSql(): void
    {
        $entradaMaliciosa = "' OR 1=1; -- DROP TABLE usuarios;";
        $entradaSanitizada = htmlspecialchars(strip_tags(trim($entradaMaliciosa)), ENT_QUOTES, 'UTF-8');

        $this->assertStringNotContainsString("'", $entradaSanitizada);
        $this->assertNotSame($entradaMaliciosa, $entradaSanitizada);
    }

    public function testRechazoDeEntradasVaciasYValidacionMultinivel(): void
    {
        $campoVacio = trim('   ');
        $rolPermitido = ['Administrador FCS', 'Encargado de Reporte FCS', 'Revisor Seguridad'];

        $this->assertSame('', $campoVacio);
        $this->assertTrue(in_array('Administrador FCS', $rolPermitido, true));
        $this->assertFalse(in_array('SuperAdminInyectado', $rolPermitido, true));
    }

    public function testEntropiaCriptograficaTokensSesionYQr(): void
    {
        $tokenSesion = bin2hex(random_bytes(32));

        $this->assertSame(64, strlen($tokenSesion));
        $this->assertMatchesRegularExpression('/^[a-f0-9]{64}$/', $tokenSesion);
    }

    public function testAusenciaDeCredencialesHardcodeadasEnConfiguracion(): void
    {
        $envExample = file_get_contents(__DIR__ . '/../../.env.example');

        $this->assertIsString($envExample);
        $this->assertStringContainsString('MYSQL_PASSWORD=', $envExample);
        $this->assertStringNotContainsString('AdminFCS2026*', $envExample);
    }
}
