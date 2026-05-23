package com.leftovershare;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.boot.web.servlet.ServletComponentScan;
import org.springframework.context.annotation.Bean;
import org.springframework.web.socket.server.standard.ServerEndpointExporter;

@SpringBootApplication(scanBasePackages = "com.leftovershare")
@ServletComponentScan(basePackages = "com.leftovershare") 
public class LeftOverShareApplication {

    public static void main(String[] args) {
        SpringApplication.run(LeftOverShareApplication.class, args);
    }

    // Explicitly set the document root for JSPs when running from IDE/target classes
    @Bean
    public org.springframework.boot.web.server.WebServerFactoryCustomizer<org.springframework.boot.web.embedded.tomcat.TomcatServletWebServerFactory> staticResourceCustomizer() {
        return factory -> {
            java.io.File root = new java.io.File("src/main/webapp");
            if (root.exists()) {
                factory.setDocumentRoot(root);
            }
        };
    }

    @Bean
    public ServerEndpointExporter serverEndpointExporter() {
        return new ServerEndpointExporter();
    }
}
