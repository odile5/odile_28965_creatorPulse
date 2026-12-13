 # CreatorPulse: Social Media Content Performance Tracker

**Student Name:** Odile IRIHO  
**Student ID:** 28965  
**Course:** INSY 8311 - PL/SQL  
**Group:** Wednesday Group C

## 1. Project Overview

CreatorPulse is a social media content performance tracking system designed for individual content creators and social media managers. It will help users monitor, compare and analyze the performance of their published content using statistics such as views, likes, comments, shares and saves.

The system will use an Oracle database and PL/SQL to manage content performance data, calculate engagement rates and identify top-performing posts.

## 2. Problem Statement

Content creators and social media managers often struggle to keep track of how their published content performs. When performance statistics are scattered across different platforms, comparing posts and identifying successful content becomes difficult.

CreatorPulse aims to address this problem by providing a centralized system for storing, organizing and analyzing social media content performance data.

## 3. Project Objectives

The main objectives are to:

- Store and manage social media accounts and published posts.
- Record post performance statistics, including views, likes, comments, shares and saves.
- Calculate engagement rates for individual posts.
- Identify and compare top-performing content.
- Generate reports that help users understand their content performance.
- Provide useful information to support future content planning and decision-making.

## 4. Data Source

The initial dataset will be obtained from Hugging Face:

**Dataset:** TikTok Videos Dataset  
**Source:** DataHive AI  
**Link:** https://huggingface.co/datasets/datahiveai/Tiktok-Videos

The dataset will be inspected to identify relevant attributes and determine which records and fields can be used in the system. The initial implementation will use TikTok data, while the database design will consider the possibility of supporting additional social media platforms in the future.

## 5. Planned Innovation

The project will include an interactive analytics dashboard developed using **Streamlit**.

The dashboard is intended to allow users to:

- View social media content performance.
- Compare engagement across posts.
- Identify top-performing content.
- Explore performance statistics through charts and reports.

The dashboard will connect to the Oracle database to display information processed and stored by the system.

## 6. Planned Database Tables

The following tables are proposed for the initial database design. Their final structure will be determined after dataset inspection and normalization.

| Table | Purpose |
|---|---|
| SYSTEM_USERS | Stores system user information. |
| PLATFORMS | Stores supported social media platforms. |
| SOCIAL_ACCOUNTS | Stores users' social media accounts. |
| ACCOUNT_ACCESS | Manages access to social media accounts. |
| CONTENT_CATEGORIES | Stores categories of published content. |
| POSTS | Stores information about published posts. |
| POST_METRICS | Stores performance statistics for posts. |
| PERFORMANCE_ALERTS | Stores alerts about post performance. |

## 7. Planned PL/SQL Features

The project will demonstrate the following PL/SQL concepts:

- **Procedures:** To register and manage posts and their performance records.
- **Functions:** To calculate engagement rates.
- **Cursors:** To retrieve and analyze top-performing posts.
- **Packages:** To organize related content management and analytics operations.
- **Triggers:** To generate performance alerts when specified conditions are met.
- **Exception Handling:** To handle invalid data and database errors.

## 8. Expected Outcome

The expected outcome is a functional social media content performance tracking system backed by an Oracle database. It will help content creators and social media managers organize performance data, understand engagement patterns and identify content that performs well.

## 9. References

1. DataHive AI. *TikTok Videos Dataset*. Hugging Face. https://huggingface.co/datasets/datahiveai/Tiktok-Videos
2. Oracle. *PL/SQL Language Reference*. https://docs.oracle.com/en/database/oracle/oracle-database/23/lnpls/

Additional academic papers, industry reports and existing-system references will be documented in the project's research log as the research phase progresses.

---

**Project Status:** Phase 0 - Topic Proposal and Registration  
**Project Name:** CreatorPulse


## Phase I – Business Process Modeling

### Selected Business Process
Post Performance Tracking and Analysis

This process explains how CreatorPulse allows users to register social media posts, manually record performance metrics, calculate engagement rates, and generate performance reports.

### Modeling Tool
diagrams.net (draw.io), using a UML Activity Diagram with two horizontal swimlanes.

### Business Process Diagram
[View Published Diagram](https://viewer.diagrams.net/?tags=%7B%7D&lightbox=1&viewer-ui=classic&highlight=0000ff&edit=_blank&layers=1&nav=1&title=CreatorPulse_Business_Process.drawio&dark=auto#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#%7B%22pageId%22%3A%22O4c-RbdNQryEvvB3VubZ%22%7D)

### Supporting Documents
- [Business Process Diagram](docs/business_process/CreatorPulse_Business_Process.drawio.pdf)
- [Business Process Explanation](docs/business_process/CreatorPulse_Business_Process_Explanation.pdf)

## Phase II – Data Sourcing, Normalization and Logical Design

### Dataset Source

The project uses the TikTok Videos Dataset from DataHive AI, obtained from Hugging Face.

- **Dataset:** TikTok Videos Dataset
- **Source:** https://huggingface.co/datasets/datahiveai/Tiktok-Videos
- **Format:** CSV
- **Records:** 2,060
- **Columns:** 14
- **Licence:** CC BY-NC 4.0

### Data Quality Assessment

The original dataset was inspected to identify missing values, duplicate records, inconsistent values, and data type issues.

- 2,060 records inspected.
- 14 original columns.
- No duplicate rows identified.
- Missing values and other quality issues documented in the dataset card.

The original raw dataset is preserved without modification.

### Normalization and Logical Design

The dataset was analyzed through UNF, 1NF, 2NF, and 3NF.

The final logical database design contains five related entities:

1. CREATORS
2. PLATFORMS
3. LOCATIONS
4. POSTS
5. POST_METRICS

Creator information is represented using anonymized identifiers in the design documentation.

### Phase II Deliverables

- [Dataset Card](data/dataset_card.md)
- [Normalization Document](docs/design/normalization.md)
- [Data Dictionary](docs/design/data_dictionary.md)
- [ERD](docs/design/erd.png)

### Tools Used

- Microsoft Excel / CSV inspection
- diagrams.net
- GitHub
- Hugging Face
  
### Phase III: Database Environment Setup

This phase focuses on preparing the Oracle database environment.

# Activities include:

Creating and configuring the project Pluggable Database (PDB).

Creating the administrative database user.

Creating dedicated data, index, and temporary tablespaces.

Configuring ARCHIVELOG mode.

Verifying the database environment.

### Phase IV: Database Design and Implementation

This phase focuses on designing and implementing the relational database.

# Activities include:

Developing the Entity Relationship Diagram (ERD).

Identifying entities, attributes, primary keys, and foreign keys.

Applying normalization principles up to Third Normal Form (3NF).

Creating tables and integrity constraints.

Creating indexes and database views.

Loading and cleaning the TikTok dataset.

Testing constraints, relationships, and data integrity.

### Phase V: PL/SQL Programming and Analytics

This phase focuses on implementing database programming and analytical functionality.

# Activities include:

Developing stored procedures and functions.

Creating PL/SQL packages.

Implementing explicit cursors and bulk processing.

Using analytical window functions.

Applying exception handling.

Managing transactions using COMMIT, ROLLBACK, and SAVEPOINT.

Testing PL/SQL objects and their expected behavior.
