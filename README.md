# Mysuru Tourism Hub

A complete, beginner-friendly **Smart Local Tourism Business Portal** for **Mysuru District, Karnataka**, built as a 2nd-year Computer Science & Engineering academic project using **Java 21**, **Jakarta Servlets**, **JSP**, **JDBC**, **MySQL**, **HTML**, **CSS**, and **JavaScript**, packaged as a **Maven WAR** for **Apache Tomcat 10.1** (ready for both local Tomcat and **Railway** cloud deployment).

---

## Project Features

1. **Home Page (`index.jsp`)**
   - Mysore Palace hero banner, responsive navigation bar, introduction to Mysuru tourism, featured tourist places, sample homestay cards, tour guide cards, and contact footer.
2. **Tourist Places (`places.jsp`)**
   - Displays **Mysore Palace**, **Chamundi Hills**, **Brindavan Gardens**, **St. Philomena Church**, and **Mysuru Zoo** (loaded dynamically from MySQL `places` table) with local images, descriptions, locations, and live search filtering.
3. **Homestays (`homestays.jsp`)**
   - Displays sample Mysuru homestay listings with name, location, price per night, demo contact number, description, search filtering, and one-click **"Book This Homestay"** buttons.
4. **Tour Guides (`guides.jsp`)**
   - Displays sample local tour guide profiles with guide name, experience, spoken languages, demo contact number, daily price, search filtering, and **"Book This Guide"** buttons.
   - *Note: All homestay and tour guide contacts are sample demonstration data for project showcase purposes, not verified real businesses.*
5. **Booking System (`booking.jsp` + `BookingServlet.java`)**
   - Captures customer name, email, phone number, service type (`Homestay` or `Tour Guide`), dynamic service selection, visit date, and number of persons.
   - Performs both client-side (`script.js`) and server-side (`BookingServlet`) validation, verifies the chosen service exists, saves to MySQL using `PreparedStatement` with status **`Pending`**, and shows a confirmation with booking ID.
6. **Admin Dashboard (`login.jsp`, `LoginServlet.java`, `admin.jsp`, `AdminServlet.java`)**
   - Session-based administrator login (`HttpSession`).
   - Displays summary statistics (Total, Pending, Approved, Rejected), status filter buttons, customer details, selected service name, visit date, and guest count.
   - Allows approving (`Approved`) or rejecting (`Rejected`) booking requests via `AdminServlet`.

---

## Technology Stack

- **Frontend:** HTML5, CSS3, Vanilla JavaScript
- **Backend:** Java 21, Jakarta Servlet API 6.0 (`jakarta.servlet.*`), JSP, JDBC
- **Database:** MySQL 8.0 (`mysuru_tourism` locally or Railway MySQL)
- **Build Tool:** Apache Maven (WAR packaging)
- **Application Server:** Apache Tomcat 10.1
- **Cloud Container:** Multi-stage `Dockerfile` (`maven:3.9-eclipse-temurin-21` -> `tomcat:10.1-jdk21`)

---

## Project Structure

```text
MysuruTourismHub/
├── Dockerfile
├── .dockerignore
├── .gitignore
├── pom.xml
├── database.sql
├── README.md
└── src/
    └── main/
        ├── java/com/tourism/
        │   ├── DBConnection.java
        │   ├── BookingServlet.java
        │   ├── AdminServlet.java
        │   └── LoginServlet.java
        ├── resources/
        │   └── db.properties.example
        └── webapp/
            ├── index.jsp
            ├── places.jsp
            ├── homestays.jsp
            ├── guides.jsp
            ├── booking.jsp
            ├── login.jsp
            ├── admin.jsp
            ├── css/style.css
            ├── js/script.js
            ├── images/
            └── WEB-INF/
                ├── web.xml
                └── jspf/
                    ├── helpers.jspf
                    ├── header.jspf
                    └── footer.jspf
```

---

## Security & Git Configuration

- `src/main/resources/db.properties` is excluded in `.gitignore` and `.dockerignore` so local database and admin passwords are **never** pushed to GitHub or baked into Docker images.
- `DBConnection.java` reads credentials from **environment variables** first (for Railway) and falls back to `src/main/resources/db.properties` for local development.

---

## Local Development Setup

### 1. Create `db.properties` from the Example Template
Copy `src/main/resources/db.properties.example` to `src/main/resources/db.properties` and replace the placeholders with your local MySQL and admin credentials:
```properties
db.driver=com.mysql.cj.jdbc.Driver
db.url=jdbc:mysql://localhost:3306/mysuru_tourism?sslMode=PREFERRED&allowPublicKeyRetrieval=true&serverTimezone=Asia/Kolkata
db.username=YOUR_MYSQL_USERNAME
db.password=YOUR_MYSQL_PASSWORD

admin.username=YOUR_ADMIN_USERNAME
admin.password=YOUR_ADMIN_PASSWORD
```

### 2. Inspect & Run `database.sql` Safely
Run `database.sql` in MySQL Workbench or the MySQL CLI (it uses `IF NOT EXISTS` and preserves existing data):
```powershell
& "C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe" -u YOUR_MYSQL_USERNAME -p < database.sql
```

### 3. Build the WAR File with Maven
```powershell
.\mvnw.cmd clean package
```
*(Or using installed Maven: `C:\Maven\apache-maven-3.10.3\bin\mvn.cmd clean package`)*

### 4. Deploy to Local Apache Tomcat 10.1.63
```powershell
Copy-Item "target\MysuruTourismHub.war" "C:\Users\Punith MN\Downloads\apache-tomcat-10.1.63-windows-x64\apache-tomcat-10.1.63\webapps\" -Force
```
Visit `http://localhost:8080/MysuruTourismHub/`.

---

## Deploying to Railway

1. **Create a MySQL service** on Railway and import `database.sql` (using Railway's MySQL public connection details in MySQL Workbench or MySQL CLI).
   - If you run `database.sql` unchanged, it creates the `mysuru_tourism` schema.
   - If you prefer using Railway's default `railway` schema, run `USE railway;` before creating the tables and inserting sample rows.
2. **Push this repository to GitHub** (verify `git status` does **not** list `src/main/resources/db.properties`).
3. **Create a Railway Web Service** from your GitHub repository — Railway automatically detects `Dockerfile`, builds `MysuruTourismHub.war` inside `maven:3.9-eclipse-temurin-21`, deploys it as `ROOT.war` on `tomcat:10.1-jdk21`, and binds Tomcat to Railway's assigned `PORT`.
4. **Add Environment Variables** in your Railway Web Service **Variables** tab:
   - Either reference Railway MySQL variables directly:
     - `MYSQLHOST` = `${{MySQL.MYSQLHOST}}`
     - `MYSQLPORT` = `${{MySQL.MYSQLPORT}}`
     - `MYSQLDATABASE` = `mysuru_tourism` *(or `${{MySQL.MYSQLDATABASE}}` if tables are in `railway`)*
     - `MYSQLUSER` = `${{MySQL.MYSQLUSER}}`
     - `MYSQLPASSWORD` = `${{MySQL.MYSQLPASSWORD}}`
   - *(Alternatively, `MYSQL_URL` / `DATABASE_URL` or `DB_URL`, `DB_USERNAME`, `DB_PASSWORD` are also supported.)*
   - Plus your admin dashboard login credentials:
     - `ADMIN_USERNAME` = `<your chosen admin username>`
     - `ADMIN_PASSWORD` = `<your chosen strong admin password>`
5. **Generate a Public Domain** in Railway (**Settings -> Networking -> Generate Domain**) and open your live portal at `/`.
