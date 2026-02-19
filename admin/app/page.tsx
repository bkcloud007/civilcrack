'use client';

import { useEffect, useState } from 'react';
import { supabaseAdmin } from '@/lib/supabase';
import { LineChart, Line, BarChart, Bar, PieChart, Pie, Cell, XAxis, YAxis, CartesianGrid, Tooltip, Legend, ResponsiveContainer } from 'recharts';

interface DashboardStats {
    totalUsers: number;
    activeUsers: number;
    totalRevenue: number;
    monthlyRevenue: number;
    totalExams: number;
    attemptsToday: number;
    premiumUsers: number;
    proUsers: number;
    freeUsers: number;
}

export default function AdminDashboard() {
    const [stats, setStats] = useState<DashboardStats | null>(null);
    const [loading, setLoading] = useState(true);

    useEffect(() => {
        fetchDashboardStats();
    }, []);

    async function fetchDashboardStats() {
        try {
            // Total users
            const { count: totalUsers } = await supabaseAdmin
                .from('users')
                .select('*', { count: 'exact', head: true });

            // Active users (last 7 days)
            const sevenDaysAgo = new Date();
            sevenDaysAgo.setDate(sevenDaysAgo.getDate() - 7);
            const { count: activeUsers } = await supabaseAdmin
                .from('user_stats')
                .select('*', { count: 'exact', head: true })
                .gte('last_active_date', sevenDaysAgo.toISOString());

            // Revenue stats
            const { data: revenueData } = await supabaseAdmin
                .from('payment_history')
                .select('amount, created_at')
                .eq('status', 'success');

            const totalRevenue = revenueData?.reduce((sum, p) => sum + p.amount, 0) || 0;

            const thisMonth = new Date();
            thisMonth.setDate(1);
            const monthlyRevenue = revenueData
                ?.filter(p => new Date(p.created_at) >= thisMonth)
                .reduce((sum, p) => sum + p.amount, 0) || 0;

            // Exam stats
            const { count: totalExams } = await supabaseAdmin
                .from('exams')
                .select('*', { count: 'exact', head: true });

            const today = new Date().toISOString().split('T')[0];
            const { count: attemptsToday } = await supabaseAdmin
                .from('exam_attempts')
                .select('*', { count: 'exact', head: true })
                .gte('created_at', today);

            // Subscription tiers
            const { count: premiumUsers } = await supabaseAdmin
                .from('users')
                .select('*', { count: 'exact', head: true })
                .eq('subscription_tier', 'premium')
                .gte('subscription_expires_at', new Date().toISOString());

            const { count: proUsers } = await supabaseAdmin
                .from('users')
                .select('*', { count: 'exact', head: true })
                .eq('subscription_tier', 'pro')
                .gte('subscription_expires_at', new Date().toISOString());

            const freeUsers = (totalUsers || 0) - (premiumUsers || 0) - (proUsers || 0);

            setStats({
                totalUsers: totalUsers || 0,
                activeUsers: activeUsers || 0,
                totalRevenue,
                monthlyRevenue,
                totalExams: totalExams || 0,
                attemptsToday: attemptsToday || 0,
                premiumUsers: premiumUsers || 0,
                proUsers: proUsers || 0,
                freeUsers,
            });
        } catch (error) {
            console.error('Failed to fetch stats:', error);
        } finally {
            setLoading(false);
        }
    }

    if (loading) {
        return (
            <div className="flex items-center justify-center h-screen">
                <div className="text-xl">Loading dashboard...</div>
            </div>
        );
    }

    if (!stats) return null;

    const tierData = [
        { name: 'Free', value: stats.freeUsers, color: '#94a3b8' },
        { name: 'Pro', value: stats.proUsers, color: '#3b82f6' },
        { name: 'Premium', value: stats.premiumUsers, color: '#10b981' },
    ];

    return (
        <div className="p-8 bg-gray-50 min-h-screen">
            <h1 className="text-3xl font-bold mb-8">CivilAura Admin Dashboard</h1>

            {/* Key Metrics */}
            <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6 mb-8">
                <MetricCard
                    title="Total Users"
                    value={stats.totalUsers.toLocaleString()}
                    subtitle={`${stats.activeUsers} active (7 days)`}
                    color="blue"
                />
                <MetricCard
                    title="Total Revenue"
                    value={`₹${stats.totalRevenue.toLocaleString()}`}
                    subtitle={`₹${stats.monthlyRevenue.toLocaleString()} this month`}
                    color="green"
                />
                <MetricCard
                    title="Total Exams"
                    value={stats.totalExams.toLocaleString()}
                    subtitle={`${stats.attemptsToday} attempts today`}
                    color="purple"
                />
                <MetricCard
                    title="Premium Users"
                    value={(stats.premiumUsers + stats.proUsers).toLocaleString()}
                    subtitle={`${((stats.premiumUsers + stats.proUsers) / stats.totalUsers * 100).toFixed(1)}% conversion`}
                    color="emerald"
                />
            </div>

            {/* Charts */}
            <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
                {/* Subscription Distribution */}
                <div className="bg-white p-6 rounded-lg shadow">
                    <h2 className="text-xl font-bold mb-4">Subscription Distribution</h2>
                    <ResponsiveContainer width="100%" height={300}>
                        <PieChart>
                            <Pie
                                data={tierData}
                                dataKey="value"
                                nameKey="name"
                                cx="50%"
                                cy="50%"
                                outerRadius={100}
                                label
                            >
                                {tierData.map((entry, index) => (
                                    <Cell key={`cell-${index}`} fill={entry.color} />
                                ))}
                            </Pie>
                            <Tooltip />
                            <Legend />
                        </PieChart>
                    </ResponsiveContainer>
                </div>

                {/* Quick Actions */}
                <div className="bg-white p-6 rounded-lg shadow">
                    <h2 className="text-xl font-bold mb-4">Quick Actions</h2>
                    <div className="grid grid-cols-2 gap-4">
                        <ActionButton label="Add Exam" icon="➕" href="/admin/exams/new" />
                        <ActionButton label="Manage Users" icon="👥" href="/admin/users" />
                        <ActionButton label="View Analytics" icon="📊" href="/admin/analytics" />
                        <ActionButton label="Feature Flags" icon="🚩" href="/admin/features" />
                        <ActionButton label="Broadcast Notification" icon="📢" href="/admin/notifications" />
                        <ActionButton label="Payment History" icon="💳" href="/admin/payments" />
                    </div>
                </div>
            </div>
        </div>
    );
}

function MetricCard({ title, value, subtitle, color }: any) {
    const colorClasses = {
        blue: 'bg-blue-50 border-blue-200 text-blue-900',
        green: 'bg-green-50 border-green-200 text-green-900',
        purple: 'bg-purple-50 border-purple-200 text-purple-900',
        emerald: 'bg-emerald-50 border-emerald-200 text-emerald-900',
    };

    return (
        <div className={`p-6 rounded-lg border-2 ${colorClasses[color as keyof typeof colorClasses]}`}>
            <h3 className="text-sm font-medium opacity-75">{title}</h3>
            <p className="text-3xl font-bold mt-2">{value}</p>
            <p className="text-sm mt-1 opacity-60">{subtitle}</p>
        </div>
    );
}

function ActionButton({ label, icon, href }: any) {
    return (
        <a
            href={href}
            className="flex flex-col items-center justify-center p-4 border-2 border-gray-200 rounded-lg hover:border-emerald-500 hover:bg-emerald-50 transition-all"
        >
            <span className="text-3xl mb-2">{icon}</span>
            <span className="text-sm font-medium text-center">{label}</span>
        </a>
    );
}
