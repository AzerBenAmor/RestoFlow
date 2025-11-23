import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server.dart';

class EmailService {
  static Future<void> sendResetCode(String recipientEmail, String code) async {
    final String username = '';
    final String password = '';

    final smtpServer = gmail(username, password);

    final htmlMessage = '''
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Réinitialisation de mot de passe</title>
    <style>
        @import url('https://fonts.googleapis.com/css2?family=Playfair+Display:wght@400;600;700&family=Inter:wght@300;400;500;600&display=swap');
        
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }
        
        body {
            font-family: 'Inter', sans-serif;
            background: linear-gradient(135deg, #1E1E1E 0%, #2A2A2A 100%);
            color: #FFFFFF;
            line-height: 1.6;
        }
        
        .container {
            max-width: 600px;
            margin: 0 auto;
            background: #1E1E1E;
            border-radius: 24px;
            overflow: hidden;
            box-shadow: 0 20px 60px rgba(0, 0, 0, 0.5);
            border: 1px solid rgba(255, 112, 67, 0.2);
        }
        
        .header {
            background: linear-gradient(135deg, #FF7043 0%, #FF5722 100%);
            padding: 40px 30px;
            text-align: center;
            position: relative;
            overflow: hidden;
        }
        
        .header::before {
            content: '';
            position: absolute;
            top: -50%;
            left: -50%;
            width: 200%;
            height: 200%;
            background: radial-gradient(circle, rgba(255,255,255,0.1) 0%, transparent 70%);
            animation: float 6s ease-in-out infinite;
        }
        
        @keyframes float {
            0%, 100% { transform: translateY(0px) rotate(0deg); }
            50% { transform: translateY(-10px) rotate(180deg); }
        }
        
        .logo {
            font-family: 'Playfair Display', serif;
            font-size: 32px;
            font-weight: 700;
            color: #FFFFFF;
            margin-bottom: 10px;
            position: relative;
            z-index: 2;
        }
        
        .subtitle {
            font-size: 16px;
            opacity: 0.9;
            position: relative;
            z-index: 2;
        }
        
        .content {
            padding: 40px 30px;
        }
        
        .greeting {
            font-size: 24px;
            font-weight: 600;
            margin-bottom: 20px;
            color: #FFFFFF;
        }
        
        .message {
            font-size: 16px;
            color: #CCCCCC;
            margin-bottom: 30px;
            line-height: 1.7;
        }
        
        .code-container {
            background: linear-gradient(135deg, #2A2A2A 0%, #1E1E1E 100%);
            border: 2px solid #FF7043;
            border-radius: 16px;
            padding: 30px;
            text-align: center;
            margin: 30px 0;
            position: relative;
            overflow: hidden;
        }
        
        .code-container::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            height: 4px;
            background: linear-gradient(90deg, #FF7043, #FF5722);
        }
        
        .code-label {
            font-size: 14px;
            color: #FF7043;
            text-transform: uppercase;
            letter-spacing: 2px;
            margin-bottom: 15px;
            font-weight: 600;
        }
        
        .code {
            font-family: 'Inter', monospace;
            font-size: 42px;
            font-weight: 700;
            color: #FF7043;
            letter-spacing: 8px;
            text-shadow: 0 4px 20px rgba(255, 112, 67, 0.4);
            background: rgba(255, 112, 67, 0.1);
            padding: 20px;
            border-radius: 12px;
            border: 1px solid rgba(255, 112, 67, 0.3);
        }
        
        .instructions {
            background: rgba(255, 112, 67, 0.05);
            border-left: 4px solid #FF7043;
            padding: 20px;
            border-radius: 8px;
            margin: 30px 0;
        }
        
        .instructions-title {
            font-weight: 600;
            color: #FF7043;
            margin-bottom: 10px;
            font-size: 16px;
        }
        
        .instructions-list {
            list-style: none;
            color: #CCCCCC;
        }
        
        .instructions-list li {
            margin-bottom: 8px;
            padding-left: 20px;
            position: relative;
        }
        
        .instructions-list li::before {
            content: '•';
            color: #FF7043;
            position: absolute;
            left: 0;
            font-weight: bold;
        }
        
        .security-note {
            background: rgba(255, 255, 255, 0.05);
            border: 1px solid rgba(255, 255, 255, 0.1);
            border-radius: 12px;
            padding: 20px;
            text-align: center;
            margin: 30px 0;
        }
        
        .security-icon {
            font-size: 24px;
            color: #FF7043;
            margin-bottom: 10px;
        }
        
        .footer {
            background: #2A2A2A;
            padding: 30px;
            text-align: center;
            border-top: 1px solid rgba(255, 255, 255, 0.1);
        }
        
        .contact {
            color: #CCCCCC;
            font-size: 14px;
            margin-bottom: 15px;
        }
        
        .copyright {
            color: #888888;
            font-size: 12px;
        }
        
        .divider {
            height: 1px;
            background: linear-gradient(90deg, transparent, #FF7043, transparent);
            margin: 30px 0;
        }
        
        @media (max-width: 600px) {
            .container {
                margin: 10px;
                border-radius: 16px;
            }
            
            .header {
                padding: 30px 20px;
            }
            
            .content {
                padding: 30px 20px;
            }
            
            .code {
                font-size: 32px;
                letter-spacing: 6px;
                padding: 15px;
            }
        }
    </style>
</head>
<body>
    <div class="container">
        <!-- En-tête -->
        <div class="header">
            <div class="logo">RestoFlow</div>
            <div class="subtitle">Réinitialisation de mot de passe</div>
        </div>
        
        <!-- Contenu principal -->
        <div class="content">
            <div class="greeting">Bonjour,</div>
            
            <div class="message">
                Vous avez demandé une réinitialisation de votre mot de passe RestoFlow. 
                Utilisez le code de vérification ci-dessous pour compléter le processus.
            </div>
            
            <!-- Code de vérification -->
            <div class="code-container">
                <div class="code-label">Code de vérification</div>
                <div class="code">$code</div>
            </div>
            
            <!-- Instructions -->
            <div class="instructions">
                <div class="instructions-title">Instructions :</div>
                <ul class="instructions-list">
                    <li>Ce code est valable pendant 15 minutes</li>
                    <li>Ne partagez jamais ce code avec personne</li>
                    <li>Si vous n'avez pas demandé cette réinitialisation, ignorez cet email</li>
                </ul>
            </div>
            
            <!-- Note de sécurité -->
            <div class="security-note">
                <div class="security-icon">🔒</div>
                <div style="color: #CCCCCC; font-size: 14px;">
                    Pour votre sécurité, ce code expirera automatiquement après utilisation.
                </div>
            </div>
            
            <div class="divider"></div>
            
            <div style="text-align: center; color: #888888; font-size: 14px;">
                Besoin d'aide ? Notre équipe support est disponible 24h/24.
            </div>
        </div>
        
        <!-- Pied de page -->
        <div class="footer">
            <div class="contact">
                📧 support@restoflow.com | 🌐 www.restoflow.com
            </div>
            <div class="copyright">
                © 2024 RestoFlow. Tous droits réservés.<br>
                Cet email a été envoyé automatiquement, merci de ne pas y répondre.
            </div>
        </div>
    </div>
</body>
</html>
    ''';

    final message = Message()
      ..from = Address(username, 'RestoFlow Support')
      ..recipients.add(recipientEmail)
      ..subject = '🔐 Code de réinitialisation RestoFlow - Sécurité requise'
      ..html = htmlMessage
      ..text = '''
RestoFlow - Réinitialisation de mot de passe

Bonjour,

Vous avez demandé une réinitialisation de votre mot de passe RestoFlow.

Votre code de vérification est : $code

Ce code est valable pendant 15 minutes.

Pour votre sécurité, ne partagez jamais ce code avec personne.

Si vous n'avez pas demandé cette réinitialisation, ignorez cet email.

Besoin d'aide ? Contactez notre support : support@restoflow.com

© 2024 RestoFlow. Tous droits réservés.
      ''';

    try {
      final sendReport = await send(message, smtpServer);
      print('✅ Email de réinitialisation envoyé avec succès à : $recipientEmail');
      print('📧 Rapport d\'envoi : ${sendReport.toString()}');
    } on MailerException catch (e) {
      print('❌ Erreur lors de l\'envoi de l\'email : $e');
      for (var p in e.problems) {
        print('🔧 Problème technique : ${p.code}: ${p.msg}');
      }
      rethrow;
    } catch (e) {
      print('❌ Erreur inattendue : $e');
      rethrow;
    }
  }
}