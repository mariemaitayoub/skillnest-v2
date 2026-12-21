SET
    NAMES utf8mb4;

DROP DATABASE IF EXISTS skillnest;

CREATE DATABASE skillnest;

USE skillnest;

CREATE TABLE
    categories (
        id int auto_increment primary key,
        nom VARCHAR(100) NOT NULL UNIQUE,
        description TEXT,
        date_creation DATE NOT NULL DEFAULT (CURRENT_DATE)
    );

CREATE TABLE
    courses (
        id int AUTO_INCREMENT PRIMARY KEY,
        titre VARCHAR(200) NOT NULL,
        description TEXT NOT NULL,
        formateur VARCHAR(200) NOT NULL,
        niveau VARCHAR(20) NOT NULL CHECK (niveau IN ("debutant", "intermediaire", "avance")),
        langue varchar(2) not null default 'fr' check (langue IN ('fr', 'ar', 'en')),
        duree INT NOT NULL CHECK (duree > 0),
        prix DECIMAL(8, 2) NOT NULL DEFAULT 0 CHECK (prix >= 0),
        note DECIMAL(2, 1) NOT NULL CHECK (note BETWEEN 0 AND 5),
        nombre_inscrit INT NOT NULL DEFAULT 0 CHECK (nombre_inscrit >= 0),
        statut VARCHAR(20) NOT NULL DEFAULT 'brouillon' CHECK (statut IN ('publie', 'brouillon')),
        date_publication DATE,
        categorie_id INT not null,
        CONSTRAINT fk_course_category FOREIGN KEY (categorie_id) REFERENCES categories (id) ON DELETE RESTRICT ON UPDATE CASCADE
    );

CREATE TABLE
    users (
        id int AUTO_INCREMENT PRIMARY KEY,
        nom VARCHAR(200) NOT NULL,
        email VARCHAR(255) NOT NULL,
        CONSTRAINT uq_users_email UNIQUE(email),
        password_hash VARCHAR(255) NOT NULL,
        role ENUM ('apprenant','admin') NOT NULL DEFAULT 'apprenant',
        created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE
    lessons(
        id INT AUTO_INCREMENT PRIMARY KEY ,
        course_id INT NOT NULL  ,
        titre VARCHAR(150) NOT NULL ,
        contenu TEXT ,
        ordre INT NOT NULL ,
        CONSTRAINT chk_lessons_ordre CHECK(ordre>0) ,
        CONSTRAINT uq_lessons_course_ordre UNIQUE(course_id,ordre),
        duree_minutes INT ,
        CONSTRAINT chk_lessons_duree CHECK (duree_minutes>=0),
        created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ,
        CONSTRAINT fk_lessons_course 
        FOREIGN KEY (course_id )
        REFERENCES courses(id)
        ON DELETE CASCADE 
        ON UPDATE CASCADE

    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS enrollments (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    course_id INT NOT NULL,
    progress TINYINT NOT NULL DEFAULT 0,
    statut ENUM('en_cours','termine') NOT NULL DEFAULT 'en_cours',
    enrolled_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_enrollments_user_course UNIQUE (user_id, course_id),
    CONSTRAINT chk_enrollments_progress CHECK (progress BETWEEN 0 AND 100),
    CONSTRAINT fk_enrollments_user
        FOREIGN KEY (user_id) REFERENCES users(id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT fk_enrollments_course
        FOREIGN KEY (course_id) REFERENCES courses(id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
