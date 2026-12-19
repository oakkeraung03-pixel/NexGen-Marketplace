//package com.nexgen.util;
//
//import com.mysql.cj.jdbc.AbandonedConnectionCleanupThread;
//import jakarta.servlet.ServletContextEvent;
//import jakarta.servlet.ServletContextListener;
//import jakarta.servlet.annotation.WebListener;
//import java.sql.Driver;
//import java.sql.DriverManager;
//import java.util.Enumeration;
//
//@WebListener
//public class AppContextListener implements ServletContextListener {
//    public void contextDestroyed(ServletContextEvent sce) {
//        // MySQL Driver ကို အတင်းပိတ်ခြင်း
//        Enumeration<Driver> drivers = DriverManager.getDrivers();
//        while (drivers.hasMoreElements()) {
//            Driver driver = drivers.nextElement();
//            try {
//                DriverManager.deregisterDriver(driver);
//            } catch (Exception e) { e.printStackTrace(); }
//        }
//        AbandonedConnectionCleanupThread.checkedShutdown();
//    }
//}