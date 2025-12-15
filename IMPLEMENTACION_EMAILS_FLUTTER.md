# 📧 Sistema de Emails con Brevo para CRM en Flutter

## Guía Completa de Implementación

Este documento explica cómo implementar un sistema de notificaciones por email en una aplicación CRM desarrollada con Flutter, usando Brevo como proveedor SMTP.

---

## 1. Requisitos Previos

### Dependencias necesarias
Agrega estas dependencias en tu `pubspec.yaml`:

```yaml
dependencies:
  flutter:
    sdk: flutter
  mailer: ^6.1.0
  dotenv: ^4.1.0
  http: ^1.1.0
```

Después ejecuta:
```bash
flutter pub get
```

---

## 2. Configuración de Variables de Entorno

### Crear archivo `.env` en la raíz del proyecto
```env
BREVO_SMTP_USER=tu-email@smtp-brevo.com
BREVO_SMTP_PASSWORD=tu-brevo-password
BREVO_SMTP_SERVER=smtp-relay.brevo.com
BREVO_SMTP_PORT=587
FROM_EMAIL=tu-email@gmail.com
```

### Actualizar `pubspec.yaml` para incluir archivos .env
```yaml
flutter:
  uses-material-design: true
  assets:
    - .env
```

---

## 3. Crear Servicio de Emails

### Archivo: `lib/services/email_service.dart`

```dart
import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class EmailService {
  static final EmailService _instance = EmailService._internal();

  factory EmailService() {
    return _instance;
  }

  EmailService._internal();

  late final SmtpServer _smtpServer;
  late final String _fromEmail;

  /// Inicializar el servicio de emails (llamar en main.dart)
  Future<void> initialize() async {
    await dotenv.load();
    
    final smtpUser = dotenv.env['BREVO_SMTP_USER'] ?? '';
    final smtpPassword = dotenv.env['BREVO_SMTP_PASSWORD'] ?? '';
    final smtpServer = dotenv.env['BREVO_SMTP_SERVER'] ?? 'smtp-relay.brevo.com';
    final smtpPort = int.parse(dotenv.env['BREVO_SMTP_PORT'] ?? '587');
    
    _fromEmail = dotenv.env['FROM_EMAIL'] ?? 'softcontrolcrm@gmail.com';
    
    _smtpServer = gmail(smtpUser, smtpPassword);
    // O si prefieres configuración manual:
    // _smtpServer = SmtpServer(
    //   smtpServer,
    //   port: smtpPort,
    //   username: smtpUser,
    //   password: smtpPassword,
    //   ssl: false,
    //   allowInsecureConnection: true,
    // );
  }

  /// Enviar email genérico
  Future<bool> sendEmail({
    required String toEmail,
    required String toName,
    required String subject,
    required String htmlContent,
  }) async {
    try {
      print('📧 Intentando enviar correo...');
      print('  De: $_fromEmail');
      print('  Para: $toEmail');
      print('  Asunto: $subject');

      final message = Message()
        ..from = Address(_fromEmail, 'SoftControl CRM')
        ..recipients.add(Address(toEmail, toName))
        ..subject = subject
        ..html = htmlContent;

      final sendReport = await send(message, _smtpServer);

      print('✅ Correo enviado exitosamente');
      print('Message ID: ${sendReport.toString()}');
      return true;
    } catch (e) {
      print('❌ Error al enviar correo: $e');
      return false;
    }
  }

  /// Email de bienvenida al cliente
  Future<bool> sendClientWelcomeEmail(String clientEmail, String clientName) async {
    final html = '''
      <!DOCTYPE html>
      <html>
      <head>
        <meta charset="UTF-8">
        <style>
          body { font-family: Arial, sans-serif; line-height: 1.6; color: #333; }
          .container { max-width: 600px; margin: 0 auto; padding: 20px; }
          .header { background: linear-gradient(to right, #3b82f6, #2563eb); color: white; padding: 20px; border-radius: 8px 8px 0 0; }
          .content { background: #f9fafb; padding: 20px; border-radius: 0 0 8px 8px; }
          .button { display: inline-block; background: #3b82f6; color: white; padding: 10px 20px; text-decoration: none; border-radius: 5px; margin-top: 15px; }
        </style>
      </head>
      <body>
        <div class="container">
          <div class="header">
            <h1>¡Bienvenido a SoftControl CRM!</h1>
          </div>
          <div class="content">
            <p>Hola $clientName,</p>
            <p>Has sido añadido exitosamente al sistema SoftControl CRM. Ahora puedes gestionar tus productos y licencias de forma eficiente.</p>
            <p>Si tienes alguna pregunta, no dudes en contactarnos.</p>
            <p>Saludos,<br>El equipo de SoftControl</p>
          </div>
        </div>
      </body>
      </html>
    ''';

    return sendEmail(
      toEmail: clientEmail,
      toName: clientName,
      subject: 'Bienvenido a SoftControl CRM',
      htmlContent: html,
    );
  }

  /// Email de notificación de nueva licencia al cliente
  Future<bool> sendLicensePurchaseEmail({
    required String clientEmail,
    required String clientName,
    required String productName,
    required int licenseDays,
    required String licenseId,
    required String expirationDate,
  }) async {
    final html = '''
      <!DOCTYPE html>
      <html>
      <head>
        <meta charset="UTF-8">
        <style>
          body { font-family: Arial, sans-serif; line-height: 1.6; color: #333; }
          .container { max-width: 600px; margin: 0 auto; padding: 20px; }
          .header { background: linear-gradient(to right, #8b5cf6, #7c3aed); color: white; padding: 20px; border-radius: 8px 8px 0 0; }
          .content { background: #f3e8ff; padding: 20px; border-radius: 0 0 8px 8px; }
          .details { background: white; padding: 15px; border-left: 4px solid #8b5cf6; margin: 15px 0; }
          .detail-row { display: flex; justify-content: space-between; padding: 8px 0; border-bottom: 1px solid #e0e0e0; }
          .detail-row:last-child { border-bottom: none; }
          .label { font-weight: bold; color: #7c3aed; }
          .value { color: #333; }
        </style>
      </head>
      <body>
        <div class="container">
          <div class="header">
            <h1>✓ Licencia Comprada Exitosamente</h1>
          </div>
          <div class="content">
            <p>Hola $clientName,</p>
            <p>¡Felicidades! Tu licencia ha sido activada exitosamente en el sistema SoftControl CRM.</p>
            
            <div class="details">
              <div class="detail-row">
                <span class="label">Producto:</span>
                <span class="value">$productName</span>
              </div>
              <div class="detail-row">
                <span class="label">ID de Licencia:</span>
                <span class="value">$licenseId</span>
              </div>
              <div class="detail-row">
                <span class="label">Duración:</span>
                <span class="value">$licenseDays días</span>
              </div>
              <div class="detail-row">
                <span class="label">Vence el:</span>
                <span class="value">$expirationDate</span>
              </div>
            </div>
            
            <p>Tu licencia está activa y lista para usar. Si tienes alguna pregunta o necesitas soporte, no dudes en contactarnos.</p>
            <p>Saludos,<br>El equipo de SoftControl</p>
          </div>
        </div>
      </body>
      </html>
    ''';

    return sendEmail(
      toEmail: clientEmail,
      toName: clientName,
      subject: 'Licencia Comprada: $productName',
      htmlContent: html,
    );
  }

  /// Email de notificación al administrador
  Future<bool> sendAdminNotificationEmail({
    required String adminEmail,
    required String subject,
    required String htmlContent,
  }) async {
    return sendEmail(
      toEmail: adminEmail,
      toName: 'Administrador',
      subject: subject,
      htmlContent: htmlContent,
    );
  }

  /// Email de actualización de licencia
  Future<bool> sendLicenseUpdateEmail({
    required String clientEmail,
    required String clientName,
    required String productName,
    required String licenseId,
    required String startDate,
    required String? endDate,
    required String status,
  }) async {
    final statusLabel = {
      'activa': 'Activa ✓',
      'inactiva': 'Inactiva ✗',
      'pendiente_pago': 'Pendiente de Pago ⏳',
    }[status] ?? status;

    final html = '''
      <!DOCTYPE html>
      <html>
      <head>
        <meta charset="UTF-8">
        <style>
          body { font-family: Arial, sans-serif; line-height: 1.6; color: #333; }
          .container { max-width: 600px; margin: 0 auto; padding: 20px; }
          .header { background: linear-gradient(to right, #3b82f6, #2563eb); color: white; padding: 20px; border-radius: 8px 8px 0 0; }
          .content { background: #f9fafb; padding: 20px; border-radius: 0 0 8px 8px; }
          .details { background: white; padding: 15px; border-left: 4px solid #3b82f6; margin: 15px 0; }
          .detail-row { display: flex; justify-content: space-between; padding: 8px 0; border-bottom: 1px solid #e0e0e0; }
          .label { font-weight: bold; color: #2563eb; }
          .value { color: #333; }
        </style>
      </head>
      <body>
        <div class="container">
          <div class="header">
            <h1>📝 Tu Licencia ha sido Actualizada</h1>
          </div>
          <div class="content">
            <p>Hola $clientName,</p>
            <p>Te informamos que tu licencia ha sido actualizada en el sistema SoftControl CRM.</p>
            
            <div class="details">
              <div class="detail-row">
                <span class="label">Producto:</span>
                <span class="value">$productName</span>
              </div>
              <div class="detail-row">
                <span class="label">ID de Licencia:</span>
                <span class="value">$licenseId</span>
              </div>
              <div class="detail-row">
                <span class="label">Fecha de Inicio:</span>
                <span class="value">$startDate</span>
              </div>
              <div class="detail-row">
                <span class="label">Fecha de Vencimiento:</span>
                <span class="value">${endDate ?? 'Perpetua'}</span>
              </div>
              <div class="detail-row">
                <span class="label">Estado:</span>
                <span class="value">$statusLabel</span>
              </div>
            </div>
            
            <p>Si tienes alguna pregunta, no dudes en contactarnos.</p>
            <p>Saludos,<br>El equipo de SoftControl</p>
          </div>
        </div>
      </body>
      </html>
    ''';

    return sendEmail(
      toEmail: clientEmail,
      toName: clientName,
      subject: 'Licencia Actualizada: $productName',
      htmlContent: html,
    );
  }
}
```

---

## 4. Inicializar en main.dart

```dart
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'services/email_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Inicializar servicio de emails
  await EmailService().initialize();
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SoftControl CRM',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const LoginScreen(),
    );
  }
}
```

---

## 5. Usar en tus Operaciones CRUD

### Ejemplo: Crear Cliente

```dart
import 'package:your_app/services/email_service.dart';

class ClientService {
  final emailService = EmailService();

  Future<bool> createClient({
    required String name,
    required String email,
    required String phone,
    required String company,
  }) async {
    try {
      // 1. Guardar cliente en BD (Firebase, Supabase, etc.)
      final clientId = await _saveClientToDatabase(
        name: name,
        email: email,
        phone: phone,
        company: company,
      );

      // 2. Enviar email de bienvenida (sin esperar resultado - fire and forget)
      emailService.sendClientWelcomeEmail(email, name).then((success) {
        if (!success) {
          print('Aviso: Email no se envió pero cliente creado');
        }
      }).catchError((e) {
        print('Error enviando email: $e');
      });

      return true;
    } catch (e) {
      print('Error creando cliente: $e');
      return false;
    }
  }

  Future<String> _saveClientToDatabase({
    required String name,
    required String email,
    required String phone,
    required String company,
  }) async {
    // Implementar según tu BD
    // Ejemplo con Supabase:
    // final response = await supabase
    //     .from('clients')
    //     .insert({'name': name, 'email': email, 'phone': phone, 'company': company})
    //     .select();
    return 'client_id_123';
  }
}
```

### Ejemplo: Comprar Licencia

```dart
class LicenseService {
  final emailService = EmailService();
  final adminEmail = 'softcontrolcrm@gmail.com';

  Future<bool> purchaseLicense({
    required String clientId,
    required String clientEmail,
    required String clientName,
    required String productName,
    required String productId,
    required int licenseDays,
    required DateTime expirationDate,
  }) async {
    try {
      // 1. Guardar licencia en BD
      final licenseId = await _saveLicenseToDatabase(
        clientId: clientId,
        productId: productId,
        licenseDays: licenseDays,
        expirationDate: expirationDate,
      );

      // 2. Enviar emails (fire and forget)
      
      // Email al cliente
      emailService.sendLicensePurchaseEmail(
        clientEmail: clientEmail,
        clientName: clientName,
        productName: productName,
        licenseDays: licenseDays,
        licenseId: licenseId,
        expirationDate: expirationDate.toString().split(' ')[0],
      );

      // Email al admin
      final adminHtml = '''
        <!DOCTYPE html>
        <html>
        <body>
          <h1>💰 Nueva Licencia Vendida</h1>
          <p>Cliente: $clientName</p>
          <p>Email: $clientEmail</p>
          <p>Producto: $productName</p>
          <p>Duración: $licenseDays días</p>
          <p>ID Licencia: $licenseId</p>
          <p>Vence: ${expirationDate.toString().split(' ')[0]}</p>
        </body>
        </html>
      ''';
      
      emailService.sendAdminNotificationEmail(
        adminEmail: adminEmail,
        subject: '[VENTA] Licencia vendida a $clientName',
        htmlContent: adminHtml,
      );

      return true;
    } catch (e) {
      print('Error comprando licencia: $e');
      return false;
    }
  }

  Future<String> _saveLicenseToDatabase({
    required String clientId,
    required String productId,
    required int licenseDays,
    required DateTime expirationDate,
  }) async {
    // Implementar según tu BD
    return 'license_id_123';
  }
}
```

---

## 6. Patrón de Envío (Fire and Forget)

**Importante**: Los emails se envían en background sin esperar respuesta:

```dart
// ✅ CORRECTO - No bloquea la operación
emailService.sendEmail(
  toEmail: email,
  toName: name,
  subject: subject,
  htmlContent: html,
).then((_) => null).catchError((_) => null);

// O más simple:
unawaited(
  emailService.sendEmail(
    toEmail: email,
    toName: name,
    subject: subject,
    htmlContent: html,
  ),
);
```

---

## 7. Credenciales Brevo

**IMPORTANTE**: Reemplaza con tus credenciales reales:

```env
BREVO_SMTP_USER=TU_USUARIO_SMTP@smtp-brevo.com
BREVO_SMTP_PASSWORD=TU_CONTRASEÑA_SMTP_BREVO
BREVO_SMTP_SERVER=smtp-relay.brevo.com
BREVO_SMTP_PORT=587
FROM_EMAIL=TU_EMAIL_VERIFICADO@gmail.com
```

### Cómo obtener tus credenciales:
1. Accede a https://app.brevo.com
2. Ve a **SMTP & API** → **SMTP**
3. Copia tu **Login SMTP** y **SMTP Key**
4. Verifica tu email remitente en **Senders**

---

## 8. Manejo de Errores

El sistema está diseñado para **no bloquear operaciones** si falla el email:

```dart
// Aunque falle el email, la licencia se crea
Future<bool> purchaseLicense(...) async {
  try {
    // Crear licencia primero
    final licenseId = await _saveLicenseToDatabase(...);
    
    // Enviar email segundo (puede fallar sin afectar licencia)
    emailService.sendLicensePurchaseEmail(...).catchError((e) {
      // Log del error pero no re-lanza excepción
      print('Email no enviado pero licencia creada: $e');
    });
    
    return true;
  } catch (e) {
    print('Error crítico: $e');
    return false;
  }
}
```

---

## 9. Checklist de Implementación

- [ ] Agregar `mailer` y `flutter_dotenv` a `pubspec.yaml`
- [ ] Crear archivo `.env` con credenciales Brevo
- [ ] Crear `lib/services/email_service.dart`
- [ ] Inicializar `EmailService` en `main.dart`
- [ ] Crear servicios para clientes, licencias, productos
- [ ] Llamar a `emailService.sendEmail()` en operaciones CRUD
- [ ] Probar envío de emails en cada flujo
- [ ] Verificar credenciales SMTP y email remitente en Brevo
- [ ] Implementar UI feedback (toast/snackbar) para confirmación

---

## 10. Tips Importantes

✅ **Fire and Forget**: Los emails se envían sin esperar confirmación
✅ **HTML Inline**: Usa CSS inline para compatibilidad máxima
✅ **Sin Dominio Requerido**: Funciona con cualquier email verificado
✅ **Manejo de Errores**: El sistema no falla aunque falte el email
✅ **Reutilizable**: Una función genérica para todos los emails
✅ **Logging**: Imprime estado del envío en consola para debugging

---

¡Éxito con tu implementación! 🚀
