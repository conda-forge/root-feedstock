About root-feedstock
====================

Feedstock license: [BSD-3-Clause](https://github.com/conda-forge/root-feedstock/blob/main/LICENSE.txt)


About root
----------

Home: https://root.cern/

Package license: LGPL-2.1-or-later

Summary: ROOT is a unified software package for the storage, processing, and analysis of scientific data: from its
acquisition to the final visualization in form of highly customizable, publication-ready plots. It is reliable,
performant and well supported, easy to use and obtain, and strives to maximize the quantity and impact of scientific
results obtained per unit cost, both of human effort and computing resources. ROOT is performance critical software
written in C++ and enables rapid prototyping powered by a unique C++ compliant interpreter called Cling. Cling also
enables performant C++ type introspection which is a building block of automatic interoperability with Python.
Thanks to its dynamic Python bindings, built on the cppjit library and CppInterOp, ROOT offers efficient, on-demand C++/Python
interoperability in a uniform cross-language execution environment.

Development: https://github.com/root-project/root/

Documentation: https://root.cern/documentation

While the feature set of the ROOT framework is vast and not everything can be supported in the conda distribution,
this package aims at enabling most of the features of ROOT. Here are a few things to try:

* `root`: you can start up a session and see the splash screen; Control-D to exit.
* `python` followed by `import ROOT` to access all ROOT functionalities via the Python bindings.
* `root --notebook` will start a notebook server with a ROOT kernel choice.
* `rootbrowse` will open a TBrowser session so you can look through files.
* `root -b -q -l $(root-config --tutdir)/analysis/dataframe/df013_InspectAnalysis.C` (from root-tutorials, installed with root) will run a DataFrame example with an animated plot.
* `root -b -q -l -n -e "std::cout << TROOT::GetTutorialDir() << std::endl;"` will print the tutorial dir.

Since ROOT 6.42, the tutorials are in `$CONDA_PREFIX/share/doc/root/tutorials` instead of `$CONDA_PREFIX/tutorials`.

See the post [here](https://iscinumpy.gitlab.io/post/root-conda/) for more information about using this Conda package.

The ROOT package will prepare the required compilers. Everything in Conda is symlinked into
`$CONDA_PREFIX` if you build things by hand; tools like CMake should find it automatically.

There is also a `root_base` package, with minimal dependecies, that libraries should depend on this to avoid
having a runtime dependency on the `compilers` package. In most cases users should use the `root` package directly,
since it adds more features (taking care of their dependencies) to facilitate usage of the ROOT Python bindings.

About root_base
---------------

Home: https://root.cern/

Package license: LGPL-2.1-or-later AND GPL-2.0-or-later AND LGPL-3.0-only AND MIT AND ISC AND GPL-3.0-or-later WITH Font-exception-2.0 AND LicenseRef-GUST-Font-License AND LicenseRef-Microsoft-Core-Fonts-EULA AND Apache-2.0 AND OFL-1.1 AND Apache-2.0 WITH LLVM-exception AND GPL-3.0-or-later WITH GCC-exception-3.1 AND BSL-1.0 AND GPL-2.0-only WITH Linux-syscall-note AND BSD-3-Clause

Summary: ROOT is a unified software package for the storage, processing, and analysis of scientific data: from its
acquisition to the final visualization in form of highly customizable, publication-ready plots. It is reliable,
performant and well supported, easy to use and obtain, and strives to maximize the quantity and impact of scientific
results obtained per unit cost, both of human effort and computing resources. ROOT is performance critical software
written in C++ and enables rapid prototyping powered by a unique C++ compliant interpreter called Cling. Cling also
enables performant C++ type introspection which is a building block of automatic interoperability with Python.
Thanks to its dynamic Python bindings, built on the cppjit library and CppInterOp, ROOT offers efficient, on-demand C++/Python
interoperability in a uniform cross-language execution environment.

Development: https://github.com/root-project/root/

Documentation: https://root.cern/documentation

While the feature set of the ROOT framework is vast and not everything can be supported in the conda distribution,
this package aims at enabling most of the features of ROOT. Here are a few things to try:

* `root`: you can start up a session and see the splash screen; Control-D to exit.
* `python` followed by `import ROOT` to access all ROOT functionalities via the Python bindings.
* `root --notebook` will start a notebook server with a ROOT kernel choice.
* `rootbrowse` will open a TBrowser session so you can look through files.
* `root -b -q -l $(root-config --tutdir)/analysis/dataframe/df013_InspectAnalysis.C` (from root-tutorials, installed with root) will run a DataFrame example with an animated plot.
* `root -b -q -l -n -e "std::cout << TROOT::GetTutorialDir() << std::endl;"` will print the tutorial dir.

Since ROOT 6.42, the tutorials are in `$CONDA_PREFIX/share/doc/root/tutorials` instead of `$CONDA_PREFIX/tutorials`.

See the post [here](https://iscinumpy.gitlab.io/post/root-conda/) for more information about using this Conda package.

The ROOT package will prepare the required compilers. Everything in Conda is symlinked into
`$CONDA_PREFIX` if you build things by hand; tools like CMake should find it automatically.

There is also a `root_base` package, with minimal dependecies, that libraries should depend on this to avoid
having a runtime dependency on the `compilers` package. In most cases users should use the `root` package directly,
since it adds more features (taking care of their dependencies) to facilitate usage of the ROOT Python bindings.

About root-openui5
------------------

Home: https://openui5.org/

Package license: Apache-2.0 AND MIT AND BSD-3-Clause AND ISC AND Unicode-3.0

Summary: The parts of the OpenUI5 runtime that ROOT's web-based GUIs use

Development: https://github.com/UI5/openui5

Documentation: https://root.cern/documentation

While the feature set of the ROOT framework is vast and not everything can be supported in the conda distribution,
this package aims at enabling most of the features of ROOT. Here are a few things to try:

* `root`: you can start up a session and see the splash screen; Control-D to exit.
* `python` followed by `import ROOT` to access all ROOT functionalities via the Python bindings.
* `root --notebook` will start a notebook server with a ROOT kernel choice.
* `rootbrowse` will open a TBrowser session so you can look through files.
* `root -b -q -l $(root-config --tutdir)/analysis/dataframe/df013_InspectAnalysis.C` (from root-tutorials, installed with root) will run a DataFrame example with an animated plot.
* `root -b -q -l -n -e "std::cout << TROOT::GetTutorialDir() << std::endl;"` will print the tutorial dir.

Since ROOT 6.42, the tutorials are in `$CONDA_PREFIX/share/doc/root/tutorials` instead of `$CONDA_PREFIX/tutorials`.

See the post [here](https://iscinumpy.gitlab.io/post/root-conda/) for more information about using this Conda package.

The ROOT package will prepare the required compilers. Everything in Conda is symlinked into
`$CONDA_PREFIX` if you build things by hand; tools like CMake should find it automatically.

There is also a `root_base` package, with minimal dependecies, that libraries should depend on this to avoid
having a runtime dependency on the `compilers` package. In most cases users should use the `root` package directly,
since it adds more features (taking care of their dependencies) to facilitate usage of the ROOT Python bindings.

About root-tutorials
--------------------

Home: https://root.cern/

Package license: LGPL-2.1-or-later AND GPL-3.0-or-later AND MIT

Summary: Tutorials for the ROOT data analysis framework

Development: https://github.com/root-project/root/

Documentation: https://root.cern/documentation

While the feature set of the ROOT framework is vast and not everything can be supported in the conda distribution,
this package aims at enabling most of the features of ROOT. Here are a few things to try:

* `root`: you can start up a session and see the splash screen; Control-D to exit.
* `python` followed by `import ROOT` to access all ROOT functionalities via the Python bindings.
* `root --notebook` will start a notebook server with a ROOT kernel choice.
* `rootbrowse` will open a TBrowser session so you can look through files.
* `root -b -q -l $(root-config --tutdir)/analysis/dataframe/df013_InspectAnalysis.C` (from root-tutorials, installed with root) will run a DataFrame example with an animated plot.
* `root -b -q -l -n -e "std::cout << TROOT::GetTutorialDir() << std::endl;"` will print the tutorial dir.

Since ROOT 6.42, the tutorials are in `$CONDA_PREFIX/share/doc/root/tutorials` instead of `$CONDA_PREFIX/tutorials`.

See the post [here](https://iscinumpy.gitlab.io/post/root-conda/) for more information about using this Conda package.

The ROOT package will prepare the required compilers. Everything in Conda is symlinked into
`$CONDA_PREFIX` if you build things by hand; tools like CMake should find it automatically.

There is also a `root_base` package, with minimal dependecies, that libraries should depend on this to avoid
having a runtime dependency on the `compilers` package. In most cases users should use the `root` package directly,
since it adds more features (taking care of their dependencies) to facilitate usage of the ROOT Python bindings.

Current build status
====================


<table><tr>
    <td>GitHub Actions</td>
    <td>
      <a href="https://github.com/conda-forge/root-feedstock/actions/workflows/conda-build.yml">
        <img src="https://github.com/conda-forge/root-feedstock/actions/workflows/conda-build.yml/badge.svg?event=push&branch=main">
      </a>
    </td>
  </tr>
    
  <tr>
    <td>Azure</td>
    <td>
      <details>
        <summary>
          <a href="https://dev.azure.com/conda-forge/feedstock-builds/_build/latest?definitionId=2612&branchName=main">
            <img src="https://dev.azure.com/conda-forge/feedstock-builds/_apis/build/status/root-feedstock?branchName=main">
          </a>
        </summary>
        <table>
          <thead><tr><th>Variant</th><th>Status</th></tr></thead>
          <tbody><tr>
              <td>osx_64_python3.11.____cpython</td>
              <td>
                <a href="https://dev.azure.com/conda-forge/feedstock-builds/_build/latest?definitionId=2612&branchName=main">
                  <img src="https://dev.azure.com/conda-forge/feedstock-builds/_apis/build/status/root-feedstock?branchName=main&jobName=osx&configuration=osx%20osx_64_python3.11.____cpython" alt="variant">
                </a>
              </td>
            </tr><tr>
              <td>osx_64_python3.12.____cpython</td>
              <td>
                <a href="https://dev.azure.com/conda-forge/feedstock-builds/_build/latest?definitionId=2612&branchName=main">
                  <img src="https://dev.azure.com/conda-forge/feedstock-builds/_apis/build/status/root-feedstock?branchName=main&jobName=osx&configuration=osx%20osx_64_python3.12.____cpython" alt="variant">
                </a>
              </td>
            </tr><tr>
              <td>osx_64_python3.13.____cp313</td>
              <td>
                <a href="https://dev.azure.com/conda-forge/feedstock-builds/_build/latest?definitionId=2612&branchName=main">
                  <img src="https://dev.azure.com/conda-forge/feedstock-builds/_apis/build/status/root-feedstock?branchName=main&jobName=osx&configuration=osx%20osx_64_python3.13.____cp313" alt="variant">
                </a>
              </td>
            </tr><tr>
              <td>osx_64_python3.14.____cp314</td>
              <td>
                <a href="https://dev.azure.com/conda-forge/feedstock-builds/_build/latest?definitionId=2612&branchName=main">
                  <img src="https://dev.azure.com/conda-forge/feedstock-builds/_apis/build/status/root-feedstock?branchName=main&jobName=osx&configuration=osx%20osx_64_python3.14.____cp314" alt="variant">
                </a>
              </td>
            </tr><tr>
              <td>osx_arm64_python3.11.____cpython</td>
              <td>
                <a href="https://dev.azure.com/conda-forge/feedstock-builds/_build/latest?definitionId=2612&branchName=main">
                  <img src="https://dev.azure.com/conda-forge/feedstock-builds/_apis/build/status/root-feedstock?branchName=main&jobName=osx&configuration=osx%20osx_arm64_python3.11.____cpython" alt="variant">
                </a>
              </td>
            </tr><tr>
              <td>osx_arm64_python3.12.____cpython</td>
              <td>
                <a href="https://dev.azure.com/conda-forge/feedstock-builds/_build/latest?definitionId=2612&branchName=main">
                  <img src="https://dev.azure.com/conda-forge/feedstock-builds/_apis/build/status/root-feedstock?branchName=main&jobName=osx&configuration=osx%20osx_arm64_python3.12.____cpython" alt="variant">
                </a>
              </td>
            </tr><tr>
              <td>osx_arm64_python3.13.____cp313</td>
              <td>
                <a href="https://dev.azure.com/conda-forge/feedstock-builds/_build/latest?definitionId=2612&branchName=main">
                  <img src="https://dev.azure.com/conda-forge/feedstock-builds/_apis/build/status/root-feedstock?branchName=main&jobName=osx&configuration=osx%20osx_arm64_python3.13.____cp313" alt="variant">
                </a>
              </td>
            </tr><tr>
              <td>osx_arm64_python3.14.____cp314</td>
              <td>
                <a href="https://dev.azure.com/conda-forge/feedstock-builds/_build/latest?definitionId=2612&branchName=main">
                  <img src="https://dev.azure.com/conda-forge/feedstock-builds/_apis/build/status/root-feedstock?branchName=main&jobName=osx&configuration=osx%20osx_arm64_python3.14.____cp314" alt="variant">
                </a>
              </td>
            </tr>
          </tbody>
        </table>
      </details>
    </td>
  </tr>
</table>

Current release info
====================

| Name | Downloads | Version | Platforms |
| --- | --- | --- | --- |
| [![Conda Recipe](https://img.shields.io/badge/recipe-root-green.svg)](https://anaconda.org/conda-forge/root) | [![Conda Downloads](https://img.shields.io/conda/dn/conda-forge/root.svg)](https://anaconda.org/conda-forge/root) | [![Conda Version](https://img.shields.io/conda/vn/conda-forge/root.svg)](https://anaconda.org/conda-forge/root) | [![Conda Platforms](https://img.shields.io/conda/pn/conda-forge/root.svg)](https://anaconda.org/conda-forge/root) |
| [![Conda Recipe](https://img.shields.io/badge/recipe-root--openui5-green.svg)](https://anaconda.org/conda-forge/root-openui5) | [![Conda Downloads](https://img.shields.io/conda/dn/conda-forge/root-openui5.svg)](https://anaconda.org/conda-forge/root-openui5) | [![Conda Version](https://img.shields.io/conda/vn/conda-forge/root-openui5.svg)](https://anaconda.org/conda-forge/root-openui5) | [![Conda Platforms](https://img.shields.io/conda/pn/conda-forge/root-openui5.svg)](https://anaconda.org/conda-forge/root-openui5) |
| [![Conda Recipe](https://img.shields.io/badge/recipe-root--tutorials-green.svg)](https://anaconda.org/conda-forge/root-tutorials) | [![Conda Downloads](https://img.shields.io/conda/dn/conda-forge/root-tutorials.svg)](https://anaconda.org/conda-forge/root-tutorials) | [![Conda Version](https://img.shields.io/conda/vn/conda-forge/root-tutorials.svg)](https://anaconda.org/conda-forge/root-tutorials) | [![Conda Platforms](https://img.shields.io/conda/pn/conda-forge/root-tutorials.svg)](https://anaconda.org/conda-forge/root-tutorials) |
| [![Conda Recipe](https://img.shields.io/badge/recipe-root__base-green.svg)](https://anaconda.org/conda-forge/root_base) | [![Conda Downloads](https://img.shields.io/conda/dn/conda-forge/root_base.svg)](https://anaconda.org/conda-forge/root_base) | [![Conda Version](https://img.shields.io/conda/vn/conda-forge/root_base.svg)](https://anaconda.org/conda-forge/root_base) | [![Conda Platforms](https://img.shields.io/conda/pn/conda-forge/root_base.svg)](https://anaconda.org/conda-forge/root_base) |
| [![Conda Recipe](https://img.shields.io/badge/recipe-root__cxx__standard-green.svg)](https://anaconda.org/conda-forge/root_cxx_standard) | [![Conda Downloads](https://img.shields.io/conda/dn/conda-forge/root_cxx_standard.svg)](https://anaconda.org/conda-forge/root_cxx_standard) | [![Conda Version](https://img.shields.io/conda/vn/conda-forge/root_cxx_standard.svg)](https://anaconda.org/conda-forge/root_cxx_standard) | [![Conda Platforms](https://img.shields.io/conda/pn/conda-forge/root_cxx_standard.svg)](https://anaconda.org/conda-forge/root_cxx_standard) |

Installing root
===============

Installing `root` from the `conda-forge` channel can be achieved by adding `conda-forge` to your channels with:

```
conda config --add channels conda-forge
conda config --set channel_priority strict
```

How to use
----------

<details>
<summary>With conda</summary>

```
conda install root root-openui5 root-tutorials root_base root_cxx_standard
```

</details>

<details>
<summary>With mamba</summary>

```
mamba install root root-openui5 root-tutorials root_base root_cxx_standard
```

</details>

<details>
<summary>With pixi</summary>

```
# for adding to your local project
pixi add root root-openui5 root-tutorials root_base root_cxx_standard
# for installing globally
pixi global install root root-openui5 root-tutorials root_base root_cxx_standard
```

</details>

Search package versions
-----------------------

It is possible to list all of the versions of `root` available on your platform:

<details>
<summary>With conda</summary>

```
conda search root --channel conda-forge
```

</details>

<details>
<summary>With mamba</summary>

```
mamba search root --channel conda-forge
```

</details>

<details>
<summary>With pixi</summary>

```
pixi search root --channel conda-forge
```

</details>

<details>
<summary>With mamba repoquery, which may provide more information</summary>

```
# Search all versions available on your platform:
mamba repoquery search root --channel conda-forge

# List packages depending on `root`:
mamba repoquery whoneeds root --channel conda-forge

# List dependencies of `root`:
mamba repoquery depends root --channel conda-forge
```

</details>



About conda-forge
=================

[![Powered by
NumFOCUS](https://img.shields.io/badge/powered%20by-NumFOCUS-orange.svg?style=flat&colorA=E1523D&colorB=007D8A)](https://numfocus.org)

conda-forge is a community-led conda channel of installable packages.
In order to provide high-quality builds, the process has been automated into the
conda-forge GitHub organization. The conda-forge organization contains one repository
for each of the installable packages. Such a repository is known as a *feedstock*.

A feedstock is made up of a conda recipe (the instructions on what and how to build
the package) and the necessary configurations for automatic building using freely
available continuous integration services. Thanks to the awesome service provided by
[Azure](https://azure.microsoft.com/en-us/services/devops/) and [GitHub](https://github.com/)
it is possible to build and upload installable packages to the
[conda-forge](https://anaconda.org/conda-forge) [anaconda.org](https://anaconda.org/)
channel for Linux, Windows and OSX respectively.

To manage the continuous integration and simplify feedstock maintenance,
[conda-smithy](https://github.com/conda-forge/conda-smithy) has been developed.
Using the ``conda-forge.yml`` within this repository, it is possible to re-render all of
this feedstock's supporting files (e.g. the CI configuration files) with ``conda smithy rerender``.

For more information, please check the [conda-forge documentation](https://conda-forge.org/docs/).

Terminology
===========

**feedstock** - the conda recipe (raw material), supporting scripts and CI configuration.

**conda-smithy** - the tool which helps orchestrate the feedstock.
                   Its primary use is in the construction of the CI ``.yml`` files
                   and simplify the management of *many* feedstocks.

**conda-forge** - the place where the feedstock and smithy live and work to
                  produce the finished article (built conda distributions)


Updating root-feedstock
=======================

If you would like to improve the root recipe or build a new
package version, please fork this repository and submit a PR. Upon submission,
your changes will be run on the appropriate platforms to give the reviewer an
opportunity to confirm that the changes result in a successful build. Once
merged, the recipe will be re-built and uploaded automatically to the
`conda-forge` channel, whereupon the built conda packages will be available for
everybody to install and use from the `conda-forge` channel.
Note that all branches in the conda-forge/root-feedstock are
immediately built and any created packages are uploaded, so PRs should be based
on branches in forks, and branches in the main repository should only be used to
build distinct package versions.

In order to produce a uniquely identifiable distribution:
 * If the version of a package **is not** being increased, please add or increase
   the [``build/number``](https://docs.conda.io/projects/conda-build/en/latest/resources/define-metadata.html#build-number-and-string).
 * If the version of a package **is** being increased, please remember to return
   the [``build/number``](https://docs.conda.io/projects/conda-build/en/latest/resources/define-metadata.html#build-number-and-string)
   back to 0.

Feedstock Maintainers
=====================

* [@chrisburr](https://github.com/chrisburr/)
* [@duncanmmacleod](https://github.com/duncanmmacleod/)
* [@henryiii](https://github.com/henryiii/)
* [@vepadulano](https://github.com/vepadulano/)

