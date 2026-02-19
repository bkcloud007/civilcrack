'use client';

import { useState } from 'react';
import { supabaseAdmin } from '@/lib/supabase';
import { toast } from 'sonner';

export default function ContentPipelinePage() {
    const [file, setFile] = useState<File | null>(null);
    const [subject, setSubject] = useState('RCC');
    const [difficulty, setDifficulty] = useState('medium');
    const [uploading, setUploading] = useState(false);
    const [extractedQuestions, setExtractedQuestions] = useState<any[]>([]);

    async function handleFileUpload(e: React.ChangeEvent<HTMLInputElement>) {
        const selectedFile = e.target.files?.[0];
        if (!selectedFile) return;

        if (selectedFile.type !== 'application/pdf') {
            toast.error('Please upload a PDF file');
            return;
        }

        if (selectedFile.size > 10 * 1024 * 1024) {
            toast.error('File size must be less than 10MB');
            return;
        }

        setFile(selectedFile);
        toast.success('PDF ready for upload');
    }

    async function processDocument() {
        if (!file) {
            toast.error('Please select a PDF file');
            return;
        }

        setUploading(true);
        try {
            // Step 1: Upload to Supabase Storage
            const fileName = `${Date.now()}-${file.name}`;
            const { data: uploadData, error: uploadError } = await supabaseAdmin
                .storage
                .from('content-uploads')
                .upload(fileName, file);

            if (uploadError) throw uploadError;

            // Step 2: Extract text from PDF (in production, use AWS Textract)
            // For now, simulate extraction
            toast.info('Extracting text from PDF...');
            await new Promise(resolve => setTimeout(resolve, 2000));

            // Step 3: Call AI for question generation (AWS Bedrock/OpenAI)
            // Simulated AI extraction
            const mockQuestions = [
                {
                    question_text: 'What is the minimum grade of concrete for RCC work as per IS 456?',
                    option_a: 'M10',
                    option_b: 'M15',
                    option_c: 'M20',
                    option_d: 'M25',
                    correct_answer: 'C',
                    explanation: 'As per IS 456-2000, M20 is the minimum grade for RCC work.',
                    difficulty,
                    topic_tags: ['IS Codes', 'Concrete', 'RCC'],
                },
                {
                    question_text: 'Maximum water-cement ratio for severe exposure condition?',
                    option_a: '0.45',
                    option_b: '0.50',
                    option_c: '0.55',
                    option_d: '0.60',
                    correct_answer: 'A',
                    explanation: 'For severe exposure, max w/c ratio is 0.45 as per IS 456.',
                    difficulty,
                    topic_tags: ['Durability', 'Water-Cement Ratio'],
                },
            ];

            setExtractedQuestions(mockQuestions);
            toast.success(`Extracted ${mockQuestions.length} questions!`);
        } catch (error: any) {
            toast.error('Processing failed: ' + error.message);
        } finally {
            setUploading(false);
        }
    }

    async function importQuestions() {
        if (extractedQuestions.length === 0) {
            toast.error('No questions to import');
            return;
        }

        try {
            // Get or create exam
            const { data: exam, error: examError } = await supabaseAdmin
                .from('exams')
                .select('id')
                .eq('subject_id', getSubjectId(subject))
                .single();

            let examId = exam?.id;

            if (!examId) {
                // Create new exam
                const { data: newExam, error: createError } = await supabaseAdmin
                    .from('exams')
                    .insert({
                        title: `${subject} Practice Set ${Date.now()}`,
                        subject_id: getSubjectId(subject),
                        total_questions: extractedQuestions.length,
                        duration_minutes: extractedQuestions.length * 2,
                        difficulty,
                    })
                    .select('id')
                    .single();

                if (createError) throw createError;
                examId = newExam.id;
            }

            // Insert questions
            const questionsToInsert = extractedQuestions.map(q => ({
                ...q,
                exam_id: examId,
                subject_id: getSubjectId(subject),
            }));

            const { error: insertError } = await supabaseAdmin
                .from('questions')
                .insert(questionsToInsert);

            if (insertError) throw insertError;

            toast.success(`✅ ${extractedQuestions.length} questions imported!`);
            setExtractedQuestions([]);
            setFile(null);
        } catch (error: any) {
            toast.error('Import failed: ' + error.message);
        }
    }

    function getSubjectId(subjectName: string): string {
        const mapping: Record<string, string> = {
            'RCC': '00000000-0000-0000-0000-000000000001',
            'SOM': '00000000-0000-0000-0000-000000000002',
            'Surveying': '00000000-0000-0000-0000-000000000003',
        };
        return mapping[subjectName] || mapping['RCC'];
    }

    return (
        <div className="p-8">
            <h1 className="text-3xl font-bold mb-8">AI Content Pipeline</h1>

            <div className="grid grid-cols-3 gap-6">
                {/* Upload Section */}
                <div className="col-span-2">
                    <div className="bg-white p-6 rounded-lg shadow space-y-6">
                        <h2 className="text-xl font-semibold">Step 1: Upload PDF</h2>

                        <div className="border-2 border-dashed border-gray-300 rounded-lg p-8 text-center">
                            <input
                                type="file"
                                accept=".pdf"
                                onChange={handleFileUpload}
                                className="hidden"
                                id="file-upload"
                            />
                            <label htmlFor="file-upload" className="cursor-pointer">
                                <div className="text-gray-600">
                                    <svg className="mx-auto h-12 w-12 text-gray-400" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                                        <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M7 16a4 4 0 01-.88-7.903A5 5 0 1115.9 6L16 6a5 5 0 011 9.9M15 13l-3-3m0 0l-3 3m3-3v12" />
                                    </svg>
                                    <p className="mt-2 text-sm">Click to upload or drag and drop</p>
                                    <p className="text-xs text-gray-500">PDF up to 10MB</p>
                                </div>
                            </label>

                            {file && (
                                <div className="mt-4 p-3 bg-green-50 rounded-lg">
                                    <p className="text-sm font-medium text-green-800">✅ {file.name}</p>
                                    <p className="text-xs text-green-600">{(file.size / 1024).toFixed(2)} KB</p>
                                </div>
                            )}
                        </div>

                        <div className="grid grid-cols-2 gap-4">
                            <div>
                                <label className="block text-sm font-medium text-gray-700 mb-2">Subject</label>
                                <select
                                    value={subject}
                                    onChange={(e) => setSubject(e.target.value)}
                                    className="w-full px-4 py-2 border rounded-lg"
                                >
                                    <option value="RCC">RCC</option>
                                    <option value="SOM">Strength of Materials</option>
                                    <option value="Surveying">Surveying</option>
                                    <option value="FM">Fluid Mechanics</option>
                                    <option value="GeoTech">Geotechnical Engineering</option>
                                </select>
                            </div>

                            <div>
                                <label className="block text-sm font-medium text-gray-700 mb-2">Difficulty</label>
                                <select
                                    value={difficulty}
                                    onChange={(e) => setDifficulty(e.target.value)}
                                    className="w-full px-4 py-2 border rounded-lg"
                                >
                                    <option value="easy">Easy</option>
                                    <option value="medium">Medium</option>
                                    <option value="hard">Hard</option>
                                </select>
                            </div>
                        </div>

                        <button
                            onClick={processDocument}
                            disabled={!file || uploading}
                            className="w-full px-6 py-3 bg-blue-600 text-white rounded-lg hover:bg-blue-700 disabled:opacity-50 disabled:cursor-not-allowed font-medium"
                        >
                            {uploading ? 'Processing...' : '🤖 Extract Questions with AI'}
                        </button>
                    </div>
                </div>

                {/* Instructions */}
                <div className="bg-gradient-to-br from-blue-50 to-indigo-50 p-6 rounded-lg">
                    <h3 className="font-semibold text-gray-900 mb-4">How it works</h3>
                    <ol className="space-y-3 text-sm text-gray-700">
                        <li className="flex gap-2">
                            <span className="font-bold text-blue-600">1.</span>
                            <span>Upload PDF (textbook, question bank, notes)</span>
                        </li>
                        <li className="flex gap-2">
                            <span className="font-bold text-blue-600">2.</span>
                            <span>AI extracts text using AWS Textract</span>
                        </li>
                        <li className="flex gap-2">
                            <span className="font-bold text-blue-600">3.</span>
                            <span>AWS Bedrock generates MCQs with explanations</span>
                        </li>
                        <li className="flex gap-2">
                            <span className="font-bold text-blue-600">4.</span>
                            <span>Review and approve questions</span>
                        </li>
                        <li className="flex gap-2">
                            <span className="font-bold text-blue-600">5.</span>
                            <span>Import to database → Live in app!</span>
                        </li>
                    </ol>

                    <div className="mt-6 p-4 bg-white rounded-lg border border-blue-200">
                        <p className="text-xs font-semibold text-gray-900 mb-2">Production Setup:</p>
                        <ul className="text-xs text-gray-600 space-y-1">
                            <li>• AWS Textract API</li>
                            <li>• AWS Bedrock (Claude 3)</li>
                            <li>• Supabase Storage</li>
                        </ul>
                    </div>
                </div>
            </div>

            {/* Extracted Questions Preview */}
            {extractedQuestions.length > 0 && (
                <div className="mt-8 bg-white p-6 rounded-lg shadow">
                    <div className="flex justify-between items-center mb-4">
                        <h2 className="text-xl font-semibold">Extracted Questions ({extractedQuestions.length})</h2>
                        <button
                            onClick={importQuestions}
                            className="px-6 py-2 bg-green-600 text-white rounded-lg hover:bg-green-700 font-medium"
                        >
                            ✅ Import All to Database
                        </button>
                    </div>

                    <div className="space-y-4 max-h-96 overflow-y-auto">
                        {extractedQuestions.map((q, idx) => (
                            <div key={idx} className="border rounded-lg p-4 hover:bg-gray-50">
                                <p className="font-medium text-gray-900 mb-2">Q{idx + 1}. {q.question_text}</p>
                                <div className="grid grid-cols-2 gap-2 text-sm">
                                    <p>A. {q.option_a}</p>
                                    <p>B. {q.option_b}</p>
                                    <p>C. {q.option_c}</p>
                                    <p>D. {q.option_d}</p>
                                </div>
                                <p className="text-sm text-green-600 mt-2">✓ Correct: {q.correct_answer}</p>
                                <p className="text-xs text-gray-600 mt-1">{q.explanation}</p>
                                <div className="flex gap-2 mt-2">
                                    {q.topic_tags.map((tag: string) => (
                                        <span key={tag} className="px-2 py-1 text-xs bg-blue-100 text-blue-800 rounded">
                                            {tag}
                                        </span>
                                    ))}
                                </div>
                            </div>
                        ))}
                    </div>
                </div>
            )}
        </div>
    );
}
