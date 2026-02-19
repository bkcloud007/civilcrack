'use client';

import { useState } from 'react';
import { supabaseAdmin } from '@/lib/supabase';
import { toast } from 'sonner';

export default function BroadcastNotificationPage() {
    const [title, setTitle] = useState('');
    const [body, setBody] = useState('');
    const [targetUsers, setTargetUsers] = useState<'all' | 'premium' | 'pro' | 'free'>('all');
    const [sending, setSending] = useState(false);

    async function sendNotification() {
        if (!title || !body) {
            toast.error('Please fill in title and body');
            return;
        }

        const confirmed = confirm(`Send notification to ${targetUsers} users?`);
        if (!confirmed) return;

        setSending(true);
        try {
            // Get target user IDs
            let query = supabaseAdmin.from('users').select('id, fcm_token');

            if (targetUsers !== 'all') {
                query = query.eq('subscription_tier', targetUsers);
            }

            const { data: users, error } = await query;

            if (error) throw error;

            // Send notifications (via Firebase Cloud Messaging)
            const notifications = users.map((user) => ({
                user_id: user.id,
                title,
                body,
                type: 'broadcast',
                created_at: new Date().toISOString(),
            }));

            await supabaseAdmin.from('notifications').insert(notifications);

            // TODO: Send FCM push notifications
            // for (const user of users) {
            //   if (user.fcm_token) {
            //     await sendFCMNotification(user.fcm_token, { title, body });
            //   }
            // }

            toast.success(`Notification sent to ${users.length} users!`);
            setTitle('');
            setBody('');
        } catch (error: any) {
            toast.error('Failed to send notification: ' + error.message);
        } finally {
            setSending(false);
        }
    }

    return (
        <div className="p-8">
            <h1 className="text-3xl font-bold mb-8">Broadcast Notification</h1>

            <div className="max-w-2xl">
                <div className="bg-white p-6 rounded-lg shadow space-y-6">
                    {/* Title */}
                    <div>
                        <label className="block text-sm font-medium text-gray-700 mb-2">
                            Notification Title
                        </label>
                        <input
                            type="text"
                            value={title}
                            onChange={(e) => setTitle(e.target.value)}
                            placeholder="e.g., New Feature: Battle Mode!"
                            className="w-full px-4 py-2 border rounded-lg"
                        />
                    </div>

                    {/* Body */}
                    <div>
                        <label className="block text-sm font-medium text-gray-700 mb-2">
                            Message
                        </label>
                        <textarea
                            value={body}
                            onChange={(e) => setBody(e.target.value)}
                            placeholder="Challenge your friends in 1v1 battles..."
                            rows={4}
                            className="w-full px-4 py-2 border rounded-lg"
                        />
                    </div>

                    {/* Target Users */}
                    <div>
                        <label className="block text-sm font-medium text-gray-700 mb-2">
                            Target Audience
                        </label>
                        <select
                            value={targetUsers}
                            onChange={(e) => setTargetUsers(e.target.value as any)}
                            className="w-full px-4 py-2 border rounded-lg"
                        >
                            <option value="all">All Users</option>
                            <option value="premium">Premium Users Only</option>
                            <option value="pro">Pro Users Only</option>
                            <option value="free">Free Users Only</option>
                        </select>
                    </div>

                    {/* Preview */}
                    <div className="bg-gray-50 p-4 rounded-lg">
                        <p className="text-xs text-gray-500 mb-2">Preview:</p>
                        <div className="bg-white p-4 rounded-lg border shadow-sm">
                            <p className="font-bold text-gray-900">{title || 'Notification Title'}</p>
                            <p className="text-gray-600 text-sm mt-1">{body || 'Notification body will appear here'}</p>
                        </div>
                    </div>

                    {/* Send Button */}
                    <button
                        onClick={sendNotification}
                        disabled={sending || !title || !body}
                        className="w-full px-6 py-3 bg-emerald-600 text-white rounded-lg hover:bg-emerald-700 disabled:opacity-50 disabled:cursor-not-allowed font-medium"
                    >
                        {sending ? 'Sending...' : 'Send Notification'}
                    </button>
                </div>

                {/* Recent Broadcasts */}
                <div className="mt-8">
                    <h2 className="text-xl font-bold mb-4">Recent Broadcasts</h2>
                    <RecentBroadcasts />
                </div>
            </div>
        </div>
    );
}

function RecentBroadcasts() {
    // TODO: Fetch recent broadcasts from database
    const mockBroadcasts = [
        {
            id: '1',
            title: 'Welcome to CivilAura!',
            body: 'Start your civil engineering exam prep journey...',
            sent_at: '2026-02-15T10:30:00',
            recipient_count: 1234,
        },
    ];

    return (
        <div className="bg-white rounded-lg shadow overflow-hidden">
            <table className="w-full">
                <thead className="bg-gray-50">
                    <tr>
                        <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase">Title</th>
                        <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase">Recipients</th>
                        <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase">Sent At</th>
                    </tr>
                </thead>
                <tbody className="divide-y divide-gray-200">
                    {mockBroadcasts.map((broadcast) => (
                        <tr key={broadcast.id}>
                            <td className="px-6 py-4">
                                <div>
                                    <div className="font-medium text-gray-900">{broadcast.title}</div>
                                    <div className="text-sm text-gray-500 truncate max-w-md">{broadcast.body}</div>
                                </div>
                            </td>
                            <td className="px-6 py-4 text-sm text-gray-500">{broadcast.recipient_count} users</td>
                            <td className="px-6 py-4 text-sm text-gray-500">
                                {new Date(broadcast.sent_at).toLocaleString()}
                            </td>
                        </tr>
                    ))}
                </tbody>
            </table>
        </div>
    );
}
