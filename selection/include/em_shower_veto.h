/**
 * @file em_shower_veto.h
 * @brief Extra-EM-shower veto, written to be applied identically to the
 * nue CC and numu CC inclusive selections.
 * @details Counts EM showers (pid <= 1: photon or electron) above a kinetic
 * energy threshold, primary AND non-primary, excluding the leading electron
 * when one exists. In the nue sample this is "everything except the signal
 * electron"; in the numu sample there is normally no leading electron, so it
 * is "every EM shower". Requiring zero extra showers therefore means the same
 * thing in both channels and removes pi0 / EM-activity events that the
 * existing no_photons cut misses:
 *   - pi0 photons that SPINE classifies as non-primary (displaced conversion),
 *   - events with two or more primary electron candidates (has_particle_
 *     multiplicity [1,1] is ">= 1", so these currently pass),
 *   - primary photons below the no_photons threshold are NOT counted unless
 *     you lower ke_threshold here.
 * Keep the KE threshold >= ~50 MeV in numu if you do not want Michel
 * electrons (endpoint 52.8 MeV) to count.
 *
 * Include after cuts.h / variables.h / particle_variables.h (same place as
 * cosmic_rejection.h).
 */
#ifndef EM_SHOWER_VETO_H
#define EM_SHOWER_VETO_H
#include <vector>
#include <cmath>

#include "framework.h"
#include "selectors.h"
#include "variables.h"
#include "particle_variables.h"

namespace vars
{
    /**
     * @brief Number of EM showers (pid <= 1) above threshold, excluding the
     * leading electron.
     * @param params params[0] = KE threshold in MeV (default 25).
     */
    template<class T>
    double n_extra_em_showers(const T & obj, std::vector<double> params={25.0,})
    {
        double ke_threshold = params.empty() ? 25.0 : params[0];
        size_t ie = selectors::leading_electron(obj);

        size_t count(0);
        for(size_t i = 0; i < obj.particles.size(); ++i)
        {
            if(i == ie) continue;                      // skip the signal electron
            const auto & p = obj.particles[i];
            if(pvars::pid(p) <= 1 && pvars::ke(p) >= ke_threshold)
                ++count;
        }
        return count;
    }
    REGISTER_VAR_SCOPE(RegistrationScope::Both, n_extra_em_showers, n_extra_em_showers);

    /**
     * @brief Total KE (MeV) in EM showers other than the leading electron.
     * Useful to look at before picking a count threshold.
     */
    template<class T>
    double extra_em_energy(const T & obj, std::vector<double> params={25.0,})
    {
        double ke_threshold = params.empty() ? 25.0 : params[0];
        size_t ie = selectors::leading_electron(obj);

        double sum(0);
        for(size_t i = 0; i < obj.particles.size(); ++i)
        {
            if(i == ie) continue;
            const auto & p = obj.particles[i];
            if(pvars::pid(p) <= 1 && pvars::ke(p) >= ke_threshold)
                sum += pvars::ke(p);
        }
        return sum;
    }
    REGISTER_VAR_SCOPE(RegistrationScope::Both, extra_em_energy, extra_em_energy);
    // Fixed-threshold wrappers: Medulla ignores "title", so each working point
    // needs its own registered name to get its own output branch.
    template<class T> double n_extra_em_25(const T & obj) { return n_extra_em_showers(obj, {25.0}); }
    REGISTER_VAR_SCOPE(RegistrationScope::Both, n_extra_em_25, n_extra_em_25);
    template<class T> double n_extra_em_50(const T & obj) { return n_extra_em_showers(obj, {50.0}); }
    REGISTER_VAR_SCOPE(RegistrationScope::Both, n_extra_em_50, n_extra_em_50);
}

namespace cuts
{
    /**
     * @brief Reject interactions with more than N extra EM showers.
     * @param params params[0] = max extra showers allowed (default 0),
     *               params[1] = KE threshold in MeV (default 25).
     * @return true if n_extra_em_showers <= params[0].
     */
    template<class T>
    bool extra_em_shower_veto(const T & obj, std::vector<double> params={0.0, 25.0})
    {
        if(params.size() != 2)
            throw std::invalid_argument("extra_em_shower_veto requires two parameters: [max_extra_showers, ke_threshold_MeV].");
        // Self-contained (no vars:: call) so it can live in cuts.h, which is
        // included by variables.h and so cannot see vars:: functions.
        size_t ie = selectors::leading_electron(obj);
        size_t count(0);
        for(size_t i = 0; i < obj.particles.size(); ++i)
        {
            if(i == ie) continue;
            const auto & p = obj.particles[i];
            if(pvars::pid(p) <= 1 && pvars::ke(p) >= params[1])
                ++count;
            if(count > params[0])
                return false;
        }
        return true;
    }
    REGISTER_CUT_SCOPE(RegistrationScope::Both, extra_em_shower_veto, extra_em_shower_veto);

    // Fixed working points (see note above about "title").
    template<class T> bool em_veto_0_25(const T & obj) { return extra_em_shower_veto(obj, {0.0, 25.0}); }
    REGISTER_CUT_SCOPE(RegistrationScope::Both, em_veto_0_25, em_veto_0_25);
    template<class T> bool em_veto_0_50(const T & obj) { return extra_em_shower_veto(obj, {0.0, 50.0}); }
    REGISTER_CUT_SCOPE(RegistrationScope::Both, em_veto_0_50, em_veto_0_50);
    template<class T> bool em_veto_1_50(const T & obj) { return extra_em_shower_veto(obj, {1.0, 50.0}); }
    REGISTER_CUT_SCOPE(RegistrationScope::Both, em_veto_1_50, em_veto_1_50);
    // nue only: single_shower_cut lives in cuts_nue.h. Remove these two in numu.
    template<class T> bool single_shower_0_25(const T & obj) { return single_shower_cut(obj, {0.0, 25.0}); }
    REGISTER_CUT_SCOPE(RegistrationScope::Both, single_shower_0_25, single_shower_0_25);
    template<class T> bool single_shower_1_25(const T & obj) { return single_shower_cut(obj, {1.0, 25.0}); }
    REGISTER_CUT_SCOPE(RegistrationScope::Both, single_shower_1_25, single_shower_1_25);
}
#endif // EM_SHOWER_VETO_H 