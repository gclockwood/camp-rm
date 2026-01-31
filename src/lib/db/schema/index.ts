import {
    pgTable,
    uuid,
    integer,
    varchar,
    text,
    date,
    boolean,
    jsonb,
    timestamp,
    pgEnum,
    unique,
    index,
    uniqueIndex,
} from 'drizzle-orm/pg-core';
import {sql} from 'drizzle-orm';

// =============================================================================
// ENUM TYPES
// =============================================================================

export const familyRoleEnum = pgEnum('family_role', [
    'parent',
    'guardian',
    'emergency_contact',
    'other_adult',
]);

export const phoneTypeEnum = pgEnum('phone_type', ['mobile', 'home', 'work']);

// =============================================================================
// CORE PERSON TABLES
// =============================================================================

export const parents = pgTable(
    'parents',
    {
        id: uuid('id').default(sql`uuid_generate_v7()`).primaryKey(),
        firstName: varchar('first_name', {length: 255}).notNull(),
        lastName: varchar('last_name', {length: 255}).notNull(),
        addressLine1: varchar('address_line_1', {length: 255}),
        addressLine2: varchar('address_line_2', {length: 255}),
        city: varchar('city', {length: 100}),
        state: varchar('state', {length: 50}),
        postalCode: varchar('postal_code', {length: 20}),
        country: varchar('country', {length: 100}).default('USA'),
        customFields: jsonb('custom_fields').default({}).notNull(),
        sourceId: varchar('source_id', {length: 255}),
        createdAt: timestamp('created_at', {withTimezone: true})
            .defaultNow()
            .notNull(),
        updatedAt: timestamp('updated_at', {withTimezone: true})
            .defaultNow()
            .notNull(),
    },
    (table) => ({
        lastNameIdx: index('idx_parents_last_name').on(table.lastName),
        sourceIdIdx: index('idx_parents_source_id').on(table.sourceId),
        nameSearchIdx: index('idx_parents_name_search').using(
            'gin',
            sql`to_tsvector
            ('english',
            ${table.firstName}
            ||
            ' '
            ||
            ${table.lastName}
            )`
        ),
        nameTrgmIdx: index('idx_parents_name_trgm').using(
            'gin',
            sql`(${table.firstName} || ' ' || ${table.lastName})
                gin_trgm_ops`
        ),
        customFieldsIdx: index('idx_parents_custom_fields').using('gin', table.customFields),
    })
);

export const campers = pgTable(
    'campers',
    {
        id: uuid('id').default(sql`uuid_generate_v7()`).primaryKey(),
        firstName: varchar('first_name', {length: 255}).notNull(),
        lastName: varchar('last_name', {length: 255}).notNull(),
        dateOfBirth: date('date_of_birth'),
        addressLine1: varchar('address_line_1', {length: 255}),
        addressLine2: varchar('address_line_2', {length: 255}),
        city: varchar('city', {length: 100}),
        state: varchar('state', {length: 50}),
        postalCode: varchar('postal_code', {length: 20}),
        country: varchar('country', {length: 100}).default('USA'),
        customFields: jsonb('custom_fields').default({}).notNull(),
        sourceId: varchar('source_id', {length: 255}),
        createdAt: timestamp('created_at', {withTimezone: true})
            .defaultNow()
            .notNull(),
        updatedAt: timestamp('updated_at', {withTimezone: true})
            .defaultNow()
            .notNull(),
    },
    (table) => ({
        lastNameIdx: index('idx_campers_last_name').on(table.lastName),
        dobIdx: index('idx_campers_dob').on(table.dateOfBirth),
        sourceIdIdx: index('idx_campers_source_id').on(table.sourceId),
        nameSearchIdx: index('idx_campers_name_search').using(
            'gin',
            sql`to_tsvector
            ('english',
            ${table.firstName}
            ||
            ' '
            ||
            ${table.lastName}
            )`
        ),
        nameTrgmIdx: index('idx_campers_name_trgm').using(
            'gin',
            sql`(${table.firstName} || ' ' || ${table.lastName})
                gin_trgm_ops`
        ),
        customFieldsIdx: index('idx_campers_custom_fields').using('gin', table.customFields),
    })
);

// =============================================================================
// CONTACT INFORMATION TABLES
// =============================================================================

export const parentEmails = pgTable(
    'parent_emails',
    {
        id: uuid('id').default(sql`uuid_generate_v7()`).primaryKey(),
        parentId: uuid('parent_id')
            .notNull()
            .references(() => parents.id, {onDelete: 'cascade'}),
        email: varchar('email', {length: 255}).notNull(),
        isPrimary: boolean('is_primary').default(false).notNull(),
        createdAt: timestamp('created_at', {withTimezone: true})
            .defaultNow()
            .notNull(),
        updatedAt: timestamp('updated_at', {withTimezone: true})
            .defaultNow()
            .notNull(),
    },
    (table) => ({
        emailIdx: index('idx_parent_emails_email').on(table.email),
        onePrimaryIdx: uniqueIndex('idx_parent_emails_one_primary')
            .on(table.parentId)
            .where(sql`${table.isPrimary}
            = true`),
        parentEmailUnique: unique().on(table.parentId, table.email),
    })
);

export const parentPhones = pgTable(
    'parent_phones',
    {
        id: uuid('id').default(sql`uuid_generate_v7()`).primaryKey(),
        parentId: uuid('parent_id')
            .notNull()
            .references(() => parents.id, {onDelete: 'cascade'}),
        phone: varchar('phone', {length: 50}).notNull(),
        phoneType: phoneTypeEnum('phone_type').default('mobile').notNull(),
        isPrimary: boolean('is_primary').default(false).notNull(),
        createdAt: timestamp('created_at', {withTimezone: true})
            .defaultNow()
            .notNull(),
        updatedAt: timestamp('updated_at', {withTimezone: true})
            .defaultNow()
            .notNull(),
    },
    (table) => ({
        onePrimaryIdx: uniqueIndex('idx_parent_phones_one_primary')
            .on(table.parentId)
            .where(sql`${table.isPrimary}
            = true`),
        parentPhoneUnique: unique().on(table.parentId, table.phone),
    })
);

export const camperEmails = pgTable(
    'camper_emails',
    {
        id: uuid('id').default(sql`uuid_generate_v7()`).primaryKey(),
        camperId: uuid('camper_id')
            .notNull()
            .references(() => campers.id, {onDelete: 'cascade'}),
        email: varchar('email', {length: 255}).notNull(),
        isPrimary: boolean('is_primary').default(false).notNull(),
        createdAt: timestamp('created_at', {withTimezone: true})
            .defaultNow()
            .notNull(),
        updatedAt: timestamp('updated_at', {withTimezone: true})
            .defaultNow()
            .notNull(),
    },
    (table) => ({
        emailIdx: index('idx_camper_emails_email').on(table.email),
        onePrimaryIdx: uniqueIndex('idx_camper_emails_one_primary')
            .on(table.camperId)
            .where(sql`${table.isPrimary}
            = true`),
        camperEmailUnique: unique().on(table.camperId, table.email),
    })
);

export const camperPhones = pgTable(
    'camper_phones',
    {
        id: uuid('id').default(sql`uuid_generate_v7()`).primaryKey(),
        camperId: uuid('camper_id')
            .notNull()
            .references(() => campers.id, {onDelete: 'cascade'}),
        phone: varchar('phone', {length: 50}).notNull(),
        phoneType: phoneTypeEnum('phone_type').default('mobile').notNull(),
        isPrimary: boolean('is_primary').default(false).notNull(),
        createdAt: timestamp('created_at', {withTimezone: true})
            .defaultNow()
            .notNull(),
        updatedAt: timestamp('updated_at', {withTimezone: true})
            .defaultNow()
            .notNull(),
    },
    (table) => ({
        onePrimaryIdx: uniqueIndex('idx_camper_phones_one_primary')
            .on(table.camperId)
            .where(sql`${table.isPrimary}
            = true`),
        camperPhoneUnique: unique().on(table.camperId, table.phone),
    })
);

// =============================================================================
// FAMILY RELATIONSHIPS
// =============================================================================

export const families = pgTable(
    'families',
    {
        id: uuid('id').default(sql`uuid_generate_v7()`).primaryKey(),
        parentId: uuid('parent_id')
            .notNull()
            .references(() => parents.id, {onDelete: 'cascade'}),
        camperId: uuid('camper_id')
            .notNull()
            .references(() => campers.id, {onDelete: 'cascade'}),
        role: familyRoleEnum('role').default('parent').notNull(),
        isPrimaryContact: boolean('is_primary_contact').default(false).notNull(),
        customFields: jsonb('custom_fields').default({}).notNull(),
        createdAt: timestamp('created_at', {withTimezone: true})
            .defaultNow()
            .notNull(),
        updatedAt: timestamp('updated_at', {withTimezone: true})
            .defaultNow()
            .notNull(),
    },
    (table) => ({
        parentIdx: index('idx_families_parent').on(table.parentId),
        camperIdx: index('idx_families_camper').on(table.camperId),
        primaryContactIdx: index('idx_families_primary_contact')
            .on(table.camperId)
            .where(sql`${table.isPrimaryContact}
            = true`),
        customFieldsIdx: index('idx_families_custom_fields').using('gin', table.customFields),
        parentCamperUnique: unique().on(table.parentId, table.camperId),
    })
);

// =============================================================================
// CAMP PROGRAM STRUCTURE
// =============================================================================

export const seasons = pgTable(
    'seasons',
    {
        id: uuid('id').default(sql`uuid_generate_v7()`).primaryKey(),
        name: varchar('name', {length: 255}).notNull(),
        year: integer('year').notNull(),
        startDate: date('start_date').notNull(),
        endDate: date('end_date').notNull(),
        customFields: jsonb('custom_fields').default({}).notNull(),
        createdAt: timestamp('created_at', {withTimezone: true})
            .defaultNow()
            .notNull(),
        updatedAt: timestamp('updated_at', {withTimezone: true})
            .defaultNow()
            .notNull(),
    },
    (table) => ({
        customFieldsIdx: index('idx_seasons_custom_fields').using('gin', table.customFields),
    })
);

export const sessions = pgTable(
    'sessions',
    {
        id: uuid('id').default(sql`uuid_generate_v7()`).primaryKey(),
        name: varchar('name', {length: 255}).notNull(),
        seasonId: uuid('season_id')
            .notNull()
            .references(() => seasons.id, {onDelete: 'cascade'}),
        startDate: date('start_date').notNull(),
        endDate: date('end_date').notNull(),
        customFields: jsonb('custom_fields').default({}).notNull(),
        createdAt: timestamp('created_at', {withTimezone: true})
            .defaultNow()
            .notNull(),
        updatedAt: timestamp('updated_at', {withTimezone: true})
            .defaultNow()
            .notNull(),
    },
    (table) => ({
        seasonIdx: index('idx_sessions_season').on(table.seasonId),
        datesIdx: index('idx_sessions_dates').on(table.startDate, table.endDate),
        // Note: Removed currentIdx partial index because CURRENT_DATE is not immutable
        // You can still query for current sessions using: WHERE end_date >= CURRENT_DATE
        customFieldsIdx: index('idx_sessions_custom_fields').using('gin', table.customFields),
    })
);

export const classes = pgTable(
    'classes',
    {
        id: uuid('id').default(sql`uuid_generate_v7()`).primaryKey(),
        name: varchar('name', {length: 255}).notNull(),
        description: text('description'),
        seasonId: uuid('season_id')
            .notNull()
            .references(() => seasons.id, {onDelete: 'cascade'}),
        customFields: jsonb('custom_fields').default({}).notNull(),
        createdAt: timestamp('created_at', {withTimezone: true})
            .defaultNow()
            .notNull(),
        updatedAt: timestamp('updated_at', {withTimezone: true})
            .defaultNow()
            .notNull(),
    },
    (table) => ({
        seasonIdx: index('idx_classes_season').on(table.seasonId),
        customFieldsIdx: index('idx_classes_custom_fields').using('gin', table.customFields),
    })
);

export const classSessions = pgTable(
    'class_sessions',
    {
        id: uuid('id').default(sql`uuid_generate_v7()`).primaryKey(),
        classId: uuid('class_id')
            .notNull()
            .references(() => classes.id, {onDelete: 'cascade'}),
        sessionId: uuid('session_id')
            .notNull()
            .references(() => sessions.id, {onDelete: 'cascade'}),
        customFields: jsonb('custom_fields').default({}).notNull(),
        createdAt: timestamp('created_at', {withTimezone: true})
            .defaultNow()
            .notNull(),
        updatedAt: timestamp('updated_at', {withTimezone: true})
            .defaultNow()
            .notNull(),
    },
    (table) => ({
        classIdx: index('idx_class_sessions_class').on(table.classId),
        sessionIdx: index('idx_class_sessions_session').on(table.sessionId),
        customFieldsIdx: index('idx_class_sessions_custom_fields').using('gin', table.customFields),
        classSessionUnique: unique().on(table.classId, table.sessionId),
    })
);

export const enrollments = pgTable(
    'enrollments',
    {
        id: uuid('id').default(sql`uuid_generate_v7()`).primaryKey(),
        camperId: uuid('camper_id')
            .notNull()
            .references(() => campers.id, {onDelete: 'cascade'}),
        classSessionId: uuid('class_session_id')
            .notNull()
            .references(() => classSessions.id, {onDelete: 'cascade'}),
        customFields: jsonb('custom_fields').default({}).notNull(),
        createdAt: timestamp('created_at', {withTimezone: true})
            .defaultNow()
            .notNull(),
        updatedAt: timestamp('updated_at', {withTimezone: true})
            .defaultNow()
            .notNull(),
    },
    (table) => ({
        camperIdx: index('idx_enrollments_camper').on(table.camperId),
        classSessionIdx: index('idx_enrollments_class_session').on(
            table.classSessionId
        ),
        customFieldsIdx: index('idx_enrollments_custom_fields').using('gin', table.customFields),
        camperClassSessionUnique: unique().on(table.camperId, table.classSessionId),
    })
);