<?php

declare(strict_types=1);

namespace App\Http\Requests\V1\Settings;

use Illuminate\Foundation\Http\FormRequest;

class UpdatePrivacyConsentRequest extends FormRequest
{
    public function authorize(): bool
    {
        return $this->user() !== null;
    }

    /**
     * @return array<string, array<int, string>>
     */
    public function rules(): array
    {
        return [
            'privacy_consent_version' => ['required', 'string', 'min:1', 'max:20'],
            'accepted' => ['required', 'boolean'],
            'analytics_opt_in' => ['sometimes', 'boolean'],
        ];
    }
}
