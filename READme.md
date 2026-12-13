# 🏋️ Mega Academy — Offline-First Gym Management System

![Version](https://img.shields.io/badge/version-0.0.1-blue.svg)
![Institution](https://img.shields.io/badge/Institution-SENAC-004A8D)
![Duration](https://img.shields.io/badge/Development%20Time-6%20Months-lightgrey)
![Status](https://img.shields.io/badge/Status-Semester%201%20of%203%20(In%20Progress)-yellow)
![Java](https://img.shields.io/badge/Upcoming-Java%20Integration-ED8B00?logo=openjdk&logoColor=white)
![MySQL](https://img.shields.io/badge/Database-MySQL-4479A1?logo=mysql&logoColor=white)
![Architecture](https://img.shields.io/badge/Architecture-Offline--First-success)

> A resilient gym management system designed to handle member check-ins, supplement POS sales, memberships, and cash flow seamlessly—even in areas with unstable internet connectivity.

---

## 🎓 Academic Context & Project Status

This project was built **from scratch over 6 months** at **SENAC** (*Serviço Nacional de Aprendizagem Comercial*) as part of the **Integrative Project: Assistant Database Administrator** (*Projeto Integrador – Assistente de Administrador de Banco de Dados*) module.

It is part of a **3-semester Technical Program in Software Development** (equivalent to an **Associate Degree** in the United States or a **Post-Secondary qualification** in Europe) and marks the successful completion of the **1st semester**.

The project was created strictly for **educational and learning purposes** and is published here to showcase my progress as part of my **personal developer portfolio**.

> 🚧 **Ongoing Project (Work in Progress):** This system is **not finished yet**! What you see here represents the complete database foundation, requirements engineering, and SQL layer delivered in Semester 1. During the **2nd semester**, I will integrate **Java** into this database architecture to build the user interface, business logic, and offline sync engine—turning Mega Academy into a complete, fully functional application.

---

## 📌 Project Overview

**Mega Academy** was conceived to solve a real-world operational bottleneck in gyms located in regions with frequent internet outages: when connectivity drops, front-desk operations cannot stop. 

The system is designed around a **hybrid offline-first architecture**: all daily operations (check-ins, registrations, sales, and payments) are persisted locally with sub-2-second response times and automatically synchronized to a central cloud database via a background thread once internet connectivity is restored.

> **Current Repository Scope (Semester 1):** Technical Documentation, Requirements Specification, Entity-Relationship (ER) Database Modeling, and full SQL DDL/DML scripts.

---

## ✨ Key Features (Designed & Modeled)

### 🏃 Front Desk & Member Management
- **Member Registration:** Full onboarding with CPF, contact details, subscription plan selection, and biometric/ID enrollment.
- **Access Control (Front Desk):** Fast check-in/check-out via CPF, member ID, or biometrics (< 2s local validation).
- **Automated Delinquency Alerts:** Real-time visual alert on the reception screen if a member with overdue fees attempts to check in.

### 🛒 Supplement POS & Cash Flow
- **Supplement Inventory Management:** Track stock quantities, delivery dates, categories, and pricing.
- **Point of Sale (POS):** Direct front-desk supplement sales with automatic inventory deduction and instant cash flow integration.
- **Real-Time Cash Flow:** Tracks all inflows (memberships and product sales) and outflows (expenses) throughout the day.

### 🔄 Reliability, Security & Offline-First Sync
- **Offline Operation:** Essential operations run smoothly without an active internet connection using an embedded local database.
- **Background Synchronization:** Every offline record is flagged (`sincronizado = FALSE`) and queued for automatic background upload to the cloud database once connectivity returns.
- **Automated Daily Backup & Audit:** Consolidates end-of-day cash closing, new registrations, and access logs into an audit backup sent to the server and the Manager's email.

---

## 👥 User Roles & Permissions (RBAC)

| Role | Permissions |
| :--- | :--- |
| **Manager (`GERENTE`)** | Full access to all modules, registrations, cash flow, audits, and automated daily reports. |
| **Attendant (`ATENDENTE`)** | Access to Member registration, Access Control (check-in/out), Supplements, and Memberships. |
| **Finance (`FINANCEIRO`)** | Access to Cash Flow management and Membership billing/payments. |

---

## 🛠️ Architecture & Tech Stack

- **Database Layer (Completed — Semester 1):** MySQL 8.x (`InnoDB`, `utf8mb4`), MySQL Workbench (EER Diagram & Reverse Engineering)
- **Application Layer (Planned — Semester 2):** Java (Desktop POS & Reception UI + JDBC + Background Sync Thread)
- **Local Embedded Database (Planned — Semester 2):** SQLite / H2 Database for offline persistence

---

## 🗄️ Database Design (ER Diagram)

The relational schema consists of **9 normalized tables** covering users, plans, members, memberships, access logs, products, sales (resolved via an associative `itens_venda` table), and cash flow. Operational tables include a `sincronizado` boolean flag to support the offline-first sync queue.

```mermaid
erDiagram
    USUARIOS ||--o{ MENSALIDADES : registers
    USUARIOS ||--o{ VENDAS : processes
    USUARIOS ||--o{ FLUXO_CAIXA : records

    PLANOS ||--o{ CLIENTES : defines
    PLANOS ||--o{ MENSALIDADES : references

    CLIENTES ||--o{ MENSALIDADES : pays
    CLIENTES ||--o{ REGISTROS_ACESSO : performs
    CLIENTES |o--o{ VENDAS : purchases

    VENDAS ||--|{ ITENS_VENDA : contains
    PRODUTOS ||--o{ ITENS_VENDA : included_in

    MENSALIDADES |o--o| FLUXO_CAIXA : generates
    VENDAS |o--o| FLUXO_CAIXA : generates
