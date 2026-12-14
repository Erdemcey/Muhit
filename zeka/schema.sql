CREATE TABLE `reports` (
	`fingerprint` text PRIMARY KEY NOT NULL,
	`zone` integer NOT NULL,
	`category` text NOT NULL,
	`created` integer NOT NULL
);
--> statement-breakpoint
CREATE INDEX `report_time` ON `reports` (`created`);