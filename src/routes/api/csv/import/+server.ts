import { json } from '@sveltejs/kit';
import type { RequestHandler } from './$types';
import Papa from 'papaparse';

export const POST: RequestHandler = async ({ request, locals }) => {
  // Auth check (assuming you're using hooks)
  const user = locals.user || await validateBearerToken(request);

  if (!user) {
    return json({ error: 'Unauthorized' }, { status: 401 });
  }

  const formData = await request.formData();
  const file = formData.get('file') as File;

  if (!file) {
    return json({ error: 'No file provided' }, { status: 400 });
  }

  const text = await file.text();
  const parsed = Papa.parse(text, { header: true });

  // Your deduplication and DB logic here
  const result = await processCSVData(parsed.data);

  return json({ success: true, imported: result.count });
};