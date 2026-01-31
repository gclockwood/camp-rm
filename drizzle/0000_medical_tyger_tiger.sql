CREATE TYPE "public"."family_role" AS ENUM('parent', 'guardian', 'emergency_contact', 'other_adult');--> statement-breakpoint
CREATE TYPE "public"."phone_type" AS ENUM('mobile', 'home', 'work');--> statement-breakpoint
CREATE TABLE "camper_emails" (
	"id" uuid PRIMARY KEY DEFAULT uuid_generate_v7() NOT NULL,
	"camper_id" uuid NOT NULL,
	"email" varchar(255) NOT NULL,
	"is_primary" boolean DEFAULT false NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "camper_emails_camper_id_email_unique" UNIQUE("camper_id","email")
);
--> statement-breakpoint
CREATE TABLE "camper_phones" (
	"id" uuid PRIMARY KEY DEFAULT uuid_generate_v7() NOT NULL,
	"camper_id" uuid NOT NULL,
	"phone" varchar(50) NOT NULL,
	"phone_type" "phone_type" DEFAULT 'mobile' NOT NULL,
	"is_primary" boolean DEFAULT false NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "camper_phones_camper_id_phone_unique" UNIQUE("camper_id","phone")
);
--> statement-breakpoint
CREATE TABLE "campers" (
	"id" uuid PRIMARY KEY DEFAULT uuid_generate_v7() NOT NULL,
	"first_name" varchar(255) NOT NULL,
	"last_name" varchar(255) NOT NULL,
	"date_of_birth" date,
	"address_line_1" varchar(255),
	"address_line_2" varchar(255),
	"city" varchar(100),
	"state" varchar(50),
	"postal_code" varchar(20),
	"country" varchar(100) DEFAULT 'USA',
	"custom_fields" jsonb DEFAULT '{}'::jsonb NOT NULL,
	"source_id" varchar(255),
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL
);
--> statement-breakpoint
CREATE TABLE "class_sessions" (
	"id" uuid PRIMARY KEY DEFAULT uuid_generate_v7() NOT NULL,
	"class_id" uuid NOT NULL,
	"session_id" uuid NOT NULL,
	"custom_fields" jsonb DEFAULT '{}'::jsonb NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "class_sessions_class_id_session_id_unique" UNIQUE("class_id","session_id")
);
--> statement-breakpoint
CREATE TABLE "classes" (
	"id" uuid PRIMARY KEY DEFAULT uuid_generate_v7() NOT NULL,
	"name" varchar(255) NOT NULL,
	"description" text,
	"season_id" uuid NOT NULL,
	"custom_fields" jsonb DEFAULT '{}'::jsonb NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL
);
--> statement-breakpoint
CREATE TABLE "enrollments" (
	"id" uuid PRIMARY KEY DEFAULT uuid_generate_v7() NOT NULL,
	"camper_id" uuid NOT NULL,
	"class_session_id" uuid NOT NULL,
	"custom_fields" jsonb DEFAULT '{}'::jsonb NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "enrollments_camper_id_class_session_id_unique" UNIQUE("camper_id","class_session_id")
);
--> statement-breakpoint
CREATE TABLE "families" (
	"id" uuid PRIMARY KEY DEFAULT uuid_generate_v7() NOT NULL,
	"parent_id" uuid NOT NULL,
	"camper_id" uuid NOT NULL,
	"role" "family_role" DEFAULT 'parent' NOT NULL,
	"is_primary_contact" boolean DEFAULT false NOT NULL,
	"custom_fields" jsonb DEFAULT '{}'::jsonb NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "families_parent_id_camper_id_unique" UNIQUE("parent_id","camper_id")
);
--> statement-breakpoint
CREATE TABLE "parent_emails" (
	"id" uuid PRIMARY KEY DEFAULT uuid_generate_v7() NOT NULL,
	"parent_id" uuid NOT NULL,
	"email" varchar(255) NOT NULL,
	"is_primary" boolean DEFAULT false NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "parent_emails_parent_id_email_unique" UNIQUE("parent_id","email")
);
--> statement-breakpoint
CREATE TABLE "parent_phones" (
	"id" uuid PRIMARY KEY DEFAULT uuid_generate_v7() NOT NULL,
	"parent_id" uuid NOT NULL,
	"phone" varchar(50) NOT NULL,
	"phone_type" "phone_type" DEFAULT 'mobile' NOT NULL,
	"is_primary" boolean DEFAULT false NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "parent_phones_parent_id_phone_unique" UNIQUE("parent_id","phone")
);
--> statement-breakpoint
CREATE TABLE "parents" (
	"id" uuid PRIMARY KEY DEFAULT uuid_generate_v7() NOT NULL,
	"first_name" varchar(255) NOT NULL,
	"last_name" varchar(255) NOT NULL,
	"address_line_1" varchar(255),
	"address_line_2" varchar(255),
	"city" varchar(100),
	"state" varchar(50),
	"postal_code" varchar(20),
	"country" varchar(100) DEFAULT 'USA',
	"custom_fields" jsonb DEFAULT '{}'::jsonb NOT NULL,
	"source_id" varchar(255),
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL
);
--> statement-breakpoint
CREATE TABLE "seasons" (
	"id" uuid PRIMARY KEY DEFAULT uuid_generate_v7() NOT NULL,
	"name" varchar(255) NOT NULL,
	"year" integer NOT NULL,
	"start_date" date NOT NULL,
	"end_date" date NOT NULL,
	"custom_fields" jsonb DEFAULT '{}'::jsonb NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL
);
--> statement-breakpoint
CREATE TABLE "sessions" (
	"id" uuid PRIMARY KEY DEFAULT uuid_generate_v7() NOT NULL,
	"name" varchar(255) NOT NULL,
	"season_id" uuid NOT NULL,
	"start_date" date NOT NULL,
	"end_date" date NOT NULL,
	"custom_fields" jsonb DEFAULT '{}'::jsonb NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL
);
--> statement-breakpoint
ALTER TABLE "camper_emails" ADD CONSTRAINT "camper_emails_camper_id_campers_id_fk" FOREIGN KEY ("camper_id") REFERENCES "public"."campers"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "camper_phones" ADD CONSTRAINT "camper_phones_camper_id_campers_id_fk" FOREIGN KEY ("camper_id") REFERENCES "public"."campers"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "class_sessions" ADD CONSTRAINT "class_sessions_class_id_classes_id_fk" FOREIGN KEY ("class_id") REFERENCES "public"."classes"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "class_sessions" ADD CONSTRAINT "class_sessions_session_id_sessions_id_fk" FOREIGN KEY ("session_id") REFERENCES "public"."sessions"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "classes" ADD CONSTRAINT "classes_season_id_seasons_id_fk" FOREIGN KEY ("season_id") REFERENCES "public"."seasons"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "enrollments" ADD CONSTRAINT "enrollments_camper_id_campers_id_fk" FOREIGN KEY ("camper_id") REFERENCES "public"."campers"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "enrollments" ADD CONSTRAINT "enrollments_class_session_id_class_sessions_id_fk" FOREIGN KEY ("class_session_id") REFERENCES "public"."class_sessions"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "families" ADD CONSTRAINT "families_parent_id_parents_id_fk" FOREIGN KEY ("parent_id") REFERENCES "public"."parents"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "families" ADD CONSTRAINT "families_camper_id_campers_id_fk" FOREIGN KEY ("camper_id") REFERENCES "public"."campers"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "parent_emails" ADD CONSTRAINT "parent_emails_parent_id_parents_id_fk" FOREIGN KEY ("parent_id") REFERENCES "public"."parents"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "parent_phones" ADD CONSTRAINT "parent_phones_parent_id_parents_id_fk" FOREIGN KEY ("parent_id") REFERENCES "public"."parents"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "sessions" ADD CONSTRAINT "sessions_season_id_seasons_id_fk" FOREIGN KEY ("season_id") REFERENCES "public"."seasons"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
CREATE INDEX "idx_camper_emails_email" ON "camper_emails" USING btree ("email");--> statement-breakpoint
CREATE UNIQUE INDEX "idx_camper_emails_one_primary" ON "camper_emails" USING btree ("camper_id") WHERE "camper_emails"."is_primary"
            = true;--> statement-breakpoint
CREATE UNIQUE INDEX "idx_camper_phones_one_primary" ON "camper_phones" USING btree ("camper_id") WHERE "camper_phones"."is_primary"
            = true;--> statement-breakpoint
CREATE INDEX "idx_campers_last_name" ON "campers" USING btree ("last_name");--> statement-breakpoint
CREATE INDEX "idx_campers_dob" ON "campers" USING btree ("date_of_birth");--> statement-breakpoint
CREATE INDEX "idx_campers_source_id" ON "campers" USING btree ("source_id");--> statement-breakpoint
CREATE INDEX "idx_campers_name_search" ON "campers" USING gin (to_tsvector
            ('english',
            "first_name"
            ||
            ' '
            ||
            "last_name"
            ));--> statement-breakpoint
CREATE INDEX "idx_campers_name_trgm" ON "campers" USING gin (("first_name" || ' ' || "last_name")
                gin_trgm_ops);--> statement-breakpoint
CREATE INDEX "idx_campers_custom_fields" ON "campers" USING gin ("custom_fields");--> statement-breakpoint
CREATE INDEX "idx_class_sessions_class" ON "class_sessions" USING btree ("class_id");--> statement-breakpoint
CREATE INDEX "idx_class_sessions_session" ON "class_sessions" USING btree ("session_id");--> statement-breakpoint
CREATE INDEX "idx_class_sessions_custom_fields" ON "class_sessions" USING gin ("custom_fields");--> statement-breakpoint
CREATE INDEX "idx_classes_season" ON "classes" USING btree ("season_id");--> statement-breakpoint
CREATE INDEX "idx_classes_custom_fields" ON "classes" USING gin ("custom_fields");--> statement-breakpoint
CREATE INDEX "idx_enrollments_camper" ON "enrollments" USING btree ("camper_id");--> statement-breakpoint
CREATE INDEX "idx_enrollments_class_session" ON "enrollments" USING btree ("class_session_id");--> statement-breakpoint
CREATE INDEX "idx_enrollments_custom_fields" ON "enrollments" USING gin ("custom_fields");--> statement-breakpoint
CREATE INDEX "idx_families_parent" ON "families" USING btree ("parent_id");--> statement-breakpoint
CREATE INDEX "idx_families_camper" ON "families" USING btree ("camper_id");--> statement-breakpoint
CREATE INDEX "idx_families_primary_contact" ON "families" USING btree ("camper_id") WHERE "families"."is_primary_contact"
            = true;--> statement-breakpoint
CREATE INDEX "idx_families_custom_fields" ON "families" USING gin ("custom_fields");--> statement-breakpoint
CREATE INDEX "idx_parent_emails_email" ON "parent_emails" USING btree ("email");--> statement-breakpoint
CREATE UNIQUE INDEX "idx_parent_emails_one_primary" ON "parent_emails" USING btree ("parent_id") WHERE "parent_emails"."is_primary"
            = true;--> statement-breakpoint
CREATE UNIQUE INDEX "idx_parent_phones_one_primary" ON "parent_phones" USING btree ("parent_id") WHERE "parent_phones"."is_primary"
            = true;--> statement-breakpoint
CREATE INDEX "idx_parents_last_name" ON "parents" USING btree ("last_name");--> statement-breakpoint
CREATE INDEX "idx_parents_source_id" ON "parents" USING btree ("source_id");--> statement-breakpoint
CREATE INDEX "idx_parents_name_search" ON "parents" USING gin (to_tsvector
            ('english',
            "first_name"
            ||
            ' '
            ||
            "last_name"
            ));--> statement-breakpoint
CREATE INDEX "idx_parents_name_trgm" ON "parents" USING gin (("first_name" || ' ' || "last_name")
                gin_trgm_ops);--> statement-breakpoint
CREATE INDEX "idx_parents_custom_fields" ON "parents" USING gin ("custom_fields");--> statement-breakpoint
CREATE INDEX "idx_seasons_custom_fields" ON "seasons" USING gin ("custom_fields");--> statement-breakpoint
CREATE INDEX "idx_sessions_season" ON "sessions" USING btree ("season_id");--> statement-breakpoint
CREATE INDEX "idx_sessions_dates" ON "sessions" USING btree ("start_date","end_date");--> statement-breakpoint
CREATE INDEX "idx_sessions_custom_fields" ON "sessions" USING gin ("custom_fields");