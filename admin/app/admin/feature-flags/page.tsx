'use client';

import { useState, useEffect } from 'react';
import { supabaseAdmin } from '@/lib/supabase';
import { toast } from 'sonner';

interface FeatureFlag {
    id: string;
    feature_key: string;
    display_name: string;
    description: string;
    is_enabled: boolean;
    rollout_percentage: number;
    target_tiers: string[];
    updated_at: string;
}

export default function FeatureFlagsPage() {
    const [flags, setFlags] = useState<FeatureFlag[]>([]);
    const [loading, setLoading] = useState(true);

    useEffect(() => {
        loadFlags();
    }, []);

    async function loadFlags() {
        try {
            const { data, error } = await supabaseAdmin
                .from('feature_flags')
                .select('*')
                .order('display_name');

            if (error) throw error;
            setFlags(data || []);
        } catch (error: any) {
            toast.error('Failed to load flags: ' + error.message);
        } finally {
            setLoading(false);
        }
    }

    async function toggleFlag(flagId: string, currentState: boolean) {
        try {
            const { error } = await supabaseAdmin
                .from('feature_flags')
                .update({
                    is_enabled: !currentState,
                    updated_at: new Date().toISOString(),
                })
                .eq('id', flagId);

            if (error) throw error;

            toast.success(`Feature ${!currentState ? 'enabled' : 'disabled'}!`);
            loadFlags();
        } catch (error: any) {
            toast.error('Failed to toggle: ' + error.message);
        }
    }

    async function updateRollout(flagId: string, percentage: number) {
        try {
            const { error } = await supabaseAdmin
                .from('feature_flags')
                .update({
                    rollout_percentage: percentage,
                    updated_at: new Date().toISOString(),
                })
                .eq('id', flagId);

            if (error) throw error;
            toast.success('Rollout updated!');
        } catch (error: any) {
            toast.error('Failed to update: ' + error.message);
        }
    }

    if (loading) {
        return <div className="p-8">Loading...</div>;
    }

    return (
        <div className="p-8">
            <div className="flex justify-between items-center mb-8">
                <div>
                    <h1 className="text-3xl font-bold">Feature Flags</h1>
                    <p className="text-gray-600 mt-1">Control features remotely without app updates</p>
                </div>
                <button
                    onClick={loadFlags}
                    className="px-4 py-2 bg-gray-100 rounded-lg hover:bg-gray-200"
                >
                    🔄 Refresh
                </button>
            </div>

            <div className="space-y-4">
                {flags.map((flag) => (
                    <div key={flag.id} className="bg-white rounded-lg shadow p-6">
                        <div className="flex items-start justify-between">
                            <div className="flex-1">
                                <div className="flex items-center gap-3 mb-2">
                                    <h3 className="text-lg font-semibold">{flag.display_name}</h3>
                                    <code className="px-2 py-1 text-xs bg-gray-100 rounded font-mono">
                                        {flag.feature_key}
                                    </code>
                                    {flag.is_enabled ? (
                                        <span className="px-2 py-1 text-xs bg-green-100 text-green-800 rounded font-medium">
                                            ✓ Enabled
                                        </span>
                                    ) : (
                                        <span className="px-2 py-1 text-xs bg-gray-100 text-gray-800 rounded font-medium">
                                            ✗ Disabled
                                        </span>
                                    )}
                                </div>
                                <p className="text-sm text-gray-600 mb-3">{flag.description}</p>

                                {/* Rollout Percentage */}
                                <div className="mb-3">
                                    <div className="flex items-center gap-4">
                                        <label className="text-sm font-medium text-gray-700">
                                            Rollout: {flag.rollout_percentage}%
                                        </label>
                                        <input
                                            type="range"
                                            min="0"
                                            max="100"
                                            step="10"
                                            value={flag.rollout_percentage}
                                            onChange={(e) => updateRollout(flag.id, parseInt(e.target.value))}
                                            className="flex-1 h-2 bg-gray-200 rounded-lg appearance-none cursor-pointer"
                                            disabled={!flag.is_enabled}
                                        />
                                    </div>
                                    <div className="mt-1 h-2 bg-gray-200 rounded-full overflow-hidden">
                                        <div
                                            className="h-full bg-blue-600 transition-all"
                                            style={{ width: `${flag.rollout_percentage}%` }}
                                        />
                                    </div>
                                </div>

                                {/* Target Tiers */}
                                <div className="flex gap-2">
                                    <span className="text-sm text-gray-600">Available for:</span>
                                    {flag.target_tiers.map((tier) => (
                                        <span
                                            key={tier}
                                            className="px-2 py-1 text-xs bg-purple-100 text-purple-800 rounded"
                                        >
                                            {tier}
                                        </span>
                                    ))}
                                </div>
                            </div>

                            {/* Toggle Switch */}
                            <button
                                onClick={() => toggleFlag(flag.id, flag.is_enabled)}
                                className={`relative inline-flex h-8 w-14 items-center rounded-full transition-colors ${flag.is_enabled ? 'bg-green-600' : 'bg-gray-300'
                                    }`}
                            >
                                <span
                                    className={`inline-block h-6 w-6 transform rounded-full bg-white transition-transform ${flag.is_enabled ? 'translate-x-7' : 'translate-x-1'
                                        }`}
                                />
                            </button>
                        </div>

                        <div className="mt-3 text-xs text-gray-500">
                            Last updated: {new Date(flag.updated_at).toLocaleString()}
                        </div>
                    </div>
                ))}
            </div>

            {/* Info Panel */}
            <div className="mt-8 bg-blue-50 border border-blue-200 rounded-lg p-6">
                <h3 className="font-semibold text-blue-900 mb-3">How Feature Flags Work</h3>
                <ul className="space-y-2 text-sm text-blue-800">
                    <li>• <strong>Enabled/Disabled:</strong> Turn features on/off instantly</li>
                    <li>• <strong>Rollout %:</strong> Gradual rollout to X% of users (A/B testing)</li>
                    <li>• <strong>Target Tiers:</strong> Restrict features to specific subscription tiers</li>
                    <li>• <strong>No App Update:</strong> Changes take effect immediately via API</li>
                </ul>

                <div className="mt-4 p-3 bg-white rounded border border-blue-300">
                    <p className="text-xs font-mono text-gray-700">
                        <strong>Mobile Usage:</strong> FeatureFlagService.isEnabled('battle_mode')
                    </p>
                </div>
            </div>
        </div>
    );
}
