package com.unitalent.db;

import com.mongodb.ConnectionString;
import com.mongodb.MongoClientSettings;
import com.mongodb.client.MongoClient;
import com.mongodb.client.MongoClients;
import com.mongodb.client.MongoDatabase;

import java.io.InputStream;
import java.util.Properties;
import java.util.concurrent.TimeUnit;

/**
 * Maneja la conexion a la base de datos NoSQL MongoDB.
 * Las credenciales reales se cargan desde src/main/resources/db.properties (ignorado por Git).
 */
public class MongoConnection {

    private static String uri = "mongodb://localhost:27017";
    private static String dbName = "unitalent";
    private static volatile MongoClient client;

    static {
        // Tomcat configura solo "org.apache.naming" en esta propiedad.
        // Agregamos el paquete DNS de la JDK para que el driver pueda resolver mongodb+srv (SRV/TXT).
        String paquetesUrl = System.getProperty("java.naming.factory.url.pkgs", "");
        if (!paquetesUrl.contains("com.sun.jndi.url")) {
            System.setProperty("java.naming.factory.url.pkgs",
                    paquetesUrl.isEmpty() ? "com.sun.jndi.url" : paquetesUrl + ":com.sun.jndi.url");
        }

        try (InputStream is = MongoConnection.class.getClassLoader().getResourceAsStream("db.properties")) {
            if (is != null) {
                Properties props = new Properties();
                props.load(is);
                uri = props.getProperty("mongo.uri", uri);
                dbName = props.getProperty("mongo.db", dbName);
            }
        } catch (Exception e) {
            System.err.println("Aviso: No se pudo cargar db.properties en MongoConnection: " + e.getMessage());
        }
    }

    private static MongoClient getClient() {
        if (client == null) {
            synchronized (MongoConnection.class) {
                if (client == null) {
                    // Timeouts cortos para que la app no quede colgada si MongoDB no responde.
                    MongoClientSettings settings = MongoClientSettings.builder()
                            .applyConnectionString(new ConnectionString(uri))
                            .applyToClusterSettings(builder ->
                                    builder.serverSelectionTimeout(5, TimeUnit.SECONDS))
                            .applyToSocketSettings(builder -> builder
                                    .connectTimeout(5, TimeUnit.SECONDS)
                                    .readTimeout(5, TimeUnit.SECONDS))
                            .build();
                    client = MongoClients.create(settings);
                }
            }
        }
        return client;
    }

    public static MongoDatabase getDatabase() {
        return getClient().getDatabase(dbName);
    }
}
