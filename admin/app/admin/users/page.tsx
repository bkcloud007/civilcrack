'use client';

import { useState } from 'react';
import { supabaseAdmin } from '@/lib/supabase';
import { toast } from 'sonner';

export default function UserManagementPage() {
    const [searchQuery, setSearchQuery] = useState('');
    const [users, setUsers] = useState<any[]>([]);
    const [loading, setLoading] = useState(false);

    async function searchUsers() {
        setLoading(true);
        try {
            const { data, error } = await supabaseAdmin
                .from('users')
                .select('*, user_stats(*)')
                .or(`name.ilike.%${searchQuery}%,phone_number.ilike.%${searchQuery}%,email.ilike.%${searchQuery}%`)
                .limit(50);

            if (error) throw error;
            setUsers(data || []);
        } catch (error: any) {
            toast.error('Search failed: ' + error.message);
        } finally {
            setLoading(false);
        }
    }

    async function banUser(userId: string) {
        if (!confirm('Ban this user?')) return;

        try {
            await supabaseAdmin
                .from('users')
                .update({ is_banned: true, banned_at: new Date().toISOString() })
                .eq('id', userId);

            toast.success('User banned');
            searchUsers();
        } catch (error: any) {
            toast.error('Failed to ban user: ' + error.message);
        }
    }

    async function unbanUser(userId: string) {
        try {
            await supabaseAdmin
                .from('users')
                .update({ is_banned: false, banned_at: null })
                .eq('id', userId);

            toast.success('User unbanned');
            searchUsers();
        } catch (error: any) {
            toast.error('Failed to unban user: ' + error.message);
        }
    }

    async function extendSubscription(userId: string, days: number) {
        try {
            const { data: user } = await supabaseAdmin
                .from('users')
                .select('subscription_expires_at')
                .eq('id', userId)
                .single();

            const currentExpiry = new Date(user.subscription_expires_at || Date.now());
            const newExpiry = new Date(currentExpiry);
            newExpiry.setDate(newExpiry.getDate() + days);

            await supabaseAdmin
                .from('users')
                .update({ subscription_expires_at: newExpiry.toISOString() })
                .eq('id', userId);

            toast.success(`Subscription extended by ${days} days`);
            searchUsers();
        } catch (error: any) {
            toast.error('Failed to extend subscription: ' + error.message);
        }
    }

    return (
        <div className="p-8">
            <h1 className="text-3xl font-bold mb-8">User Management</h1>

            {/* Search Bar */}
            <div className="bg-white p-6 rounded-lg shadow mb-6">
                <div className="flex gap-4">
                    <input
                        type="text"
                        placeholder="Search by name, phone, or email..."
                        value={searchQuery}
                        onChange={(e) => setSearchQuery(e.target.value)}
                        onKeyDown={(e) => e.key === 'Enter' && searchUsers()}
                        className="flex-1 px-4 py-2 border rounded-lg"
                    />
                    <button
                        onClick={searchUsers}
                        disabled={loading}
                        className="px-6 py-2 bg-emerald-600 text-white rounded-lg hover:bg-emerald-700 disabled:opacity-50"
                    >
                        {loading ? 'Searching...' : 'Search'}
                    </button>
                </div>
            </div>

            {/* Users Table */}
            {users.length > 0 && (
                <div className="bg-white rounded-lg shadow overflow-hidden">
                    <table className="w-full">
                        <thead className="bg-gray-50">
                            <tr>
                                <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase">User</th>
                                <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase">Phone</th>
                                <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase">Tier</th>
                                <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase">Streak</th>
                                <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase">Status</th>
                                <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase">Actions</th>
                            </tr>
                        </thead>
                        <tbody className="divide-y divide-gray-200">
                            {users.map((user) => (
                                <tr key={user.id} className={user.is_banned ? 'bg-red-50' : ''}>
                                    <td className="px-6 py-4">
                                        <div>
                                            <div className="font-medium text-gray-900">{user.name}</div>
                                            <div className="text-sm text-gray-500">{user.email || 'No email'}</div>
                                        </div>
                                    </td>
                                    <td className="px-6 py-4 text-sm text-gray-500">{user.phone_number}</td>
                                    <td className="px-6 py-4">
                                        <span className={`px-2 py-1 text-xs rounded-full ${user.subscription_tier === 'premium' ? 'bg-purple-100 text-purple-800' :
                                                user.subscription_tier === 'pro' ? 'bg-blue-100 text-blue-800' :
                                                    'bg-gray-100 text-gray-800'
                                            }`}>
                                            {user.subscription_tier || 'free'}
                                        </span>
                                    </td>
                                    <td className="px-6 py-4 text-sm text-gray-500">
                                        {user.user_stats?.[0]?.current_streak || 0} days
                                    </td>
                                    <td className="px-6 py-4">
                                        {user.is_banned ? (
                                            <span className="px-2 py-1 text-xs rounded-full bg-red-100 text-red-800">
                                                Banned
                                            </span>
                                        ) : (
                                            <span className="px-2 py-1 text-xs rounded-full bg-green-100 text-green-800">
                                                Active
                                            </span>
                                        )}
                                    </td>
                                    <td className="px-6 py-4">
                                        <div className="flex gap-2">
                                            {user.is_banned ? (
                                                <button
                                                    onClick={() => unbanUser(user.id)}
                                                    className="text-sm text-green-600 hover:text-green-900"
                                                >
                                                    Unban
                                                </button>
                                            ) : (
                                                <button
                                                    onClick={() => banUser(user.id)}
                                                    className="text-sm text-red-600 hover:text-red-900"
                                                >
                                                    Ban
                                                </button>
                                            )}
                                            <button
                                                onClick={() => extendSubscription(user.id, 30)}
                                                className="text-sm text-blue-600 hover:text-blue-900"
                                            >
                                                +30 days
                                            </button>
                                            <button
                                                onClick={() => {
                                                    navigator.clipboard.writeText(user.id);
                                                    toast.success('User ID copied');
                                                }}
                                                className="text-sm text-gray-600 hover:text-gray-900"
                                            >
                                                Copy ID
                                            </button>
                                        </div>
                                    </td>
                                </tr>
                            ))}
                        </tbody>
                    </table>
                </div>
            )}

            {users.length === 0 && !loading && (
                <div className="text-center py-12 text-gray-500">
                    Search for users to manage them
                </div>
            )}
        </div>
    );
}
