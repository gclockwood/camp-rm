import { betterAuth } from "better-auth";
import { sveltekitCookies } from "better-auth/svelte-kit";
import { env } from "$env/dynamic/private";
import Database from "better-sqlite3";
import { getRequestEvent } from "$app/server";

export const auth = betterAuth({
	database: new Database("./db.sqlite"),
	emailAndPassword: {
		enabled: true,
		async sendResetPassword(url, user) {
			console.log("Reset password url:", url);
		},
	},
	emailVerification: {
		sendOnSignUp: false, // TODO enable this option to send email to the user on sign up
		// sendVerificationEmail: async ({ user, url, token }, request) => {
		// 	// TODO add function(s) to send verification email.
		// },
	},
    plugins: [sveltekitCookies(getRequestEvent)],
});