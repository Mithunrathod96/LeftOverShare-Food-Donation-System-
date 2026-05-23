package com.leftovershare.utill;

import java.util.Properties;
import jakarta.mail.*;               // Jakarta Mail (not javax.mail)
import jakarta.mail.internet.*;

public class EmailUtil {

    public static void sendEmail(String to, String subject, String messageText) {
        final String from = "shreyashreya04058@gmail.com";   // change this 
        final String password = "kssh bflr rvzz sdzu"; // Gmail App Password

        Properties props = new Properties();
        props.put("mail.smtp.auth", "true");
        props.put("mail.smtp.starttls.enable", "true");
        props.put("mail.smtp.host", "smtp.gmail.com");
        props.put("mail.smtp.port", "587");

        // ✅ Create session with authenticator
        Session session = Session.getInstance(props, new jakarta.mail.Authenticator() {
            @Override
            protected PasswordAuthentication getPasswordAuthentication() {
                return new PasswordAuthentication(from, password);
            }
        });

        try {
            // ✅ Build message
            Message message = new MimeMessage(session);
            message.setFrom(new InternetAddress(from));
            message.setRecipients(Message.RecipientType.TO, InternetAddress.parse(to));
            message.setSubject(subject);
            message.setText(messageText);

            // ✅ Send
            Transport.send(message);
            System.out.println("✅ Email sent to " + to);

        } catch (MessagingException e) {
            e.printStackTrace();
        }
    }
}
