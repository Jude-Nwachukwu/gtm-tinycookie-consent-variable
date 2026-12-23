# TinyCookie Consent State – GTM Custom Variable

A Google Tag Manager **Web Custom Variable Template** that reads consent preferences from [TinyCookie](https://tinycookie.com/) and returns the consent state for individual categories or all categories.

The template reads the `tinycookie_acc` cookie to determine whether consent has been granted or denied for each category. If the cookie is unavailable, it checks whether the TinyCookie global variable exists and applies a default consent state.

## Features

- Reads consent preferences from the `tinycookie_acc` cookie.
- Supports individual consent category checks.
- Supports returning all consent categories in a single object.
- Checks for the TinyCookie global variable when the consent cookie is unavailable.
- Provides optional output transformations for granted, denied and undefined states.
- Does not call or execute the TinyCookie function.

## Consent Categories

The template recognises the following consent tokens stored in the `tinycookie_acc` cookie:

| Cookie Token | Consent Category |
|---|---|
| `req` | Required |
| `func` | Functional |
| `anal` | Analytics |
| `mark` | Marketing |

For example, a cookie containing:

```text
req,func,anal,mark
```

indicates that consent has been granted for all four categories.

## How It Works

The template follows a cookie-first approach:

1. It checks whether the `tinycookie_acc` cookie exists.
2. If the cookie exists, it checks the relevant consent token.
3. If the token exists, the category returns `granted`; otherwise, it returns `denied`.
4. If the cookie does not exist, the template checks whether the `tinycookie` global variable is available.
5. If TinyCookie is available, Required returns `granted`, while the optional categories return `denied`.
6. If neither the cookie nor the TinyCookie global variable is available, the result is `undefined`, unless the undefined transformation option is enabled.

The cookie takes priority whenever it exists.

## Template Configuration

### 1. Consent State Check Type

Choose how you want the variable to return consent information.

- **All Consent State Check:** Returns the consent state for all four categories in one object.
- **Specific Consent State:** Returns the consent state for one selected category.

### 2. Consent Category Check

Available when **Specific Consent State** is selected.

Choose one of the following categories:

- Analytics
- Required Cookies
- Marketing
- Functional Cookies

### 3. Optional Configuration

Enable this option to customise the values returned by the variable.

**Granted State**

Choose how granted consent should be represented:

- `accept`
- `true`

**Denied State**

Choose how denied consent should be represented:

- `deny`
- `false`

**Undefined Transformation**

Enable **Also transform undefined to denied** to return `denied` when the consent state would otherwise be `undefined`.

These transformations apply only when Optional Configuration is enabled.

## Output Examples

### All Consent State Check

With the cookie value:

```text
req,func,anal
```

The default output is:

```json
{
  "Required": "granted",
  "Marketing": "denied",
  "Functional": "granted",
  "Analytics": "granted"
}
```

### Specific Consent State

If the selected category is Marketing and the cookie contains:

```text
req,func,mark
```

The returned value is:

```text
granted
```

### Cookie Unavailable, TinyCookie Available

When the `tinycookie_acc` cookie is unavailable but the TinyCookie global variable exists, the default output is:

```json
{
  "Required": "granted",
  "Marketing": "denied",
  "Functional": "denied",
  "Analytics": "denied"
}
```

### TinyCookie Unavailable

When neither the consent cookie nor the TinyCookie global variable is available, the variable returns `undefined`.

If the undefined transformation is enabled, it returns `denied` instead.

## Installation

### Option 1: Import from GitHub

1. Download the template file (`.tpl`) from this repository.
2. Open your Google Tag Manager account.
3. Navigate to **Templates**.
4. Under **Variable Templates**, click **New**.
5. Open the template options menu and select **Import**.
6. Select the downloaded `.tpl` file.
7. Review the template and save it.

### Option 2: Google Tag Manager Template Gallery

Once the template has been submitted to and approved for the Google Tag Manager Community Template Gallery, you can find and add it directly from the gallery.

1. Open your GTM container.
2. Navigate to **Templates**.
3. Under **Variable Templates**, click **Search Gallery**.
4. Search for the template name.
5. Select the template and add it to your workspace.

*Gallery availability is subject to Google's review and approval.*

## Usage

After adding the template:

1. Navigate to **Variables** in your GTM container.
2. Click **New**.
3. Select **TinyCookie Consent State** from the Custom Variables section.
4. Configure the consent check type and any optional settings.
5. Save the variable.
6. Reference the variable wherever you need to use the TinyCookie consent state in your GTM setup.

## Permissions

The template requires the following permissions:

| Permission | Purpose |
|---|---|
| Reads cookie values | Allows the template to read the `tinycookie_acc` cookie. |
| Accesses global variables | Allows the template to check whether the `tinycookie` global variable exists. |

The template only reads the TinyCookie global variable. It does not execute the function or modify any global variables.

## Important Notes

- The `tinycookie_acc` cookie is the primary source of consent information.
- When the cookie exists, its contents determine the consent state, even if the TinyCookie global variable is unavailable.
- The fallback behaviour applies only when the consent cookie is absent.
- The variable reads the current cookie value when GTM evaluates it. It does not independently listen for consent changes. Ensure GTM reevaluates the variable when you need an updated state.
- This template is designed for **Web Google Tag Manager containers**.

## License

This project is licensed under the **Apache License 2.0**.

See the [LICENSE](LICENSE) file for details.

## More free resources from DumbData

- [GA4 Audit Tool](https://dumbdata.co/tools-and-templates/free-google-analytics-ga4-audit-tool/): find issues in your GA4 setup and data.
- [UTM Audit Tool](https://dumbdata.co/tools-and-templates/free-utm-audit-tool/): check your campaign tagging for errors and inconsistencies.
- [The Botler for GA4](https://dumbdata.co/tools-and-templates/google-analytics-ga4-bot-traffic-detector-analyzer/): detect and analyze bot traffic in your GA4 data.
- [Tools and Templates](https://dumbdata.co/tools-and-templates/): measurement tools and ready-made tracking templates.
- [GTM Custom Template Collection](https://dumbdata.co/gtm-custom-templates/): templates for web and server-side containers.
- [Event Listeners](https://dumbdata.co/listeners/): scripts for tracking forms, chat widgets, video players and more.
- [Worksheets](https://dumbdata.co/implementation-worksheet/): documents for planning and managing your tracking setup.

## Credits

Built by **Jude Nwachukwu Onyejekwe** and [DumbData](https://dumbdata.co/).
