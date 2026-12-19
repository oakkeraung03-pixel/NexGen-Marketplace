//package com.nexgen.listener.AppContextListener;
//
//import jakarta.servlet.ServletContextEvent;
//import jakarta.servlet.ServletContextListener;
//import jakarta.servlet.annotation.WebListener;
//import com.mysql.cj.jdbc.AbandonedConnectionCleanupThread;
//import java.sql.Driver;
//import java.sql.DriverManager;
//import java.sql.SQLException;
//import java.util.Enumeration;
//
//@WebListener
//public class AppContextListener implements ServletContextListener {
//
//    @Override
//    public void contextDestroyed(ServletContextEvent sce) {
//        // 1. MySQL Driver တွေကို Unregister လုပ်မယ်
//        Enumeration<Driver> drivers = DriverManager.getDrivers();
//        while (drivers.hasMoreElements()) {
//            Driver driver = drivers.nextElement();
//            try {
//                DriverManager.deregisterDriver(driver);
//            } catch (SQLException e) {
//                e.printStackTrace();
//            }
//        }
//        // 2. MySQL Cleanup Thread ကို ပိတ်မယ်
//        AbandonedConnectionCleanupThread.checkedShutdown();
//    }
//}